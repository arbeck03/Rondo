import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
import 'package:jplayer/src/core/listenbrainz/listening_time.dart';
import 'package:jplayer/src/core/scrobbling/scrobbler.dart';
import 'package:jplayer/src/domain/providers/listening_time_provider.dart';

Map<String, Object?> _listen(
  int ts, {
  String artist = 'Morphine',
  int? durationMs = 180000,
  List<Map<String, Object?>>? mapped,
}) => {
  'listened_at': ts,
  'track_metadata': {
    'artist_name': artist,
    'track_name': 'Song $ts',
    'additional_info': {'duration_ms': ?durationMs},
    if (mapped != null) 'mbid_mapping': {'artists': mapped},
  },
};

HistoryListen _parsed(Map<String, Object?> json) =>
    HistoryListen.fromJson(json)!;

/// Serves [all] (newest first) a page at a time, like ListenBrainz.
class _FakeClient extends ListenBrainzClient {
  _FakeClient(this.all, {this.pageSize = 1000});

  final List<Map<String, Object?>> all;
  final int pageSize;
  final requests = <int?>[];
  var rateLimitOnce = false;

  @override
  Future<List<Map<String, Object?>>> userListens(
    String userName, {
    int? maxTs,
    int count = 1000,
    String? token,
    String apiUrl = ListenBrainzClient.defaultApiUrl,
  }) async {
    requests.add(maxTs);
    if (rateLimitOnce) {
      rateLimitOnce = false;
      throw ScrobbleException.fromStatus(429, 'slow down');
    }
    return all
        .where((l) => maxTs == null || (l['listened_at']! as int) < maxTs)
        .take(count)
        .toList();
  }
}

void main() {
  group('HistoryListen.fromJson', () {
    test('reads length in ms or seconds', () {
      expect(_parsed(_listen(1)).duration, const Duration(minutes: 3));
      final seconds = _listen(1, durationMs: null);
      ((seconds['track_metadata']! as Map)['additional_info']!
              as Map)['duration'] =
          200;
      expect(_parsed(seconds).duration, const Duration(seconds: 200));
      expect(_parsed(_listen(1, durationMs: null)).duration, isNull);
    });

    test('splits credits by the MusicBrainz mapping', () {
      final listen = _parsed(
        _listen(
          1,
          artist: 'A feat. B',
          mapped: [
            {'artist_credit_name': 'A', 'artist_mbid': 'a-id'},
            {'artist_credit_name': 'B', 'artist_mbid': 'b-id'},
          ],
        ),
      );
      expect(listen.artists, [
        (name: 'A', mbid: 'a-id'),
        (name: 'B', mbid: 'b-id'),
      ]);
    });

    test('skips entries without a time or artist', () {
      expect(HistoryListen.fromJson({'track_metadata': {}}), isNull);
      expect(
        HistoryListen.fromJson({
          'listened_at': 1,
          'track_metadata': {'track_name': 'x'},
        }),
        isNull,
      );
    });
  });

  group('listeningTimeOf', () {
    test('ranks artists by time, not by plays', () {
      final time = listeningTimeOf([
        for (var i = 0; i < 5; i++)
          _parsed(_listen(i, artist: 'Short', durationMs: 60000)),
        _parsed(_listen(10, artist: 'Long', durationMs: 20 * 60000)),
      ]);
      expect(time.artists.map((a) => a.name), ['Long', 'Short']);
      expect(time.artists.first.time, const Duration(minutes: 20));
      expect(time.artists.last.time, const Duration(minutes: 5));
      expect(time.artists.last.listens, 5);
      expect(time.total, const Duration(minutes: 25));
    });

    test('merges names case-insensitively and counts each artist fully', () {
      final time = listeningTimeOf([
        _parsed(_listen(1, artist: 'morphine')),
        _parsed(
          _listen(
            2,
            mapped: [
              {'artist_credit_name': 'Morphine', 'artist_mbid': 'm-id'},
              {'artist_credit_name': 'Guest'},
            ],
          ),
        ),
      ]);
      final morphine = time.artists.firstWhere((a) => a.name == 'morphine');
      expect(morphine.time, const Duration(minutes: 6));
      expect(morphine.mbid, 'm-id');
      expect(
        time.artists.firstWhere((a) => a.name == 'Guest').time,
        const Duration(minutes: 3),
      );
      expect(time.total, const Duration(minutes: 6));
    });

    test('estimates missing lengths from the median', () {
      final time = listeningTimeOf([
        _parsed(_listen(1, durationMs: 120000)),
        _parsed(_listen(2, durationMs: 240000)),
        _parsed(_listen(3, durationMs: 240000)),
        _parsed(_listen(4, durationMs: null)),
      ]);
      expect(time.estimatedListens, 1);
      expect(time.total, const Duration(minutes: 14));
    });

    test('uses a typical length when nothing has one', () {
      final time = listeningTimeOf([_parsed(_listen(1, durationMs: null))]);
      expect(time.total, typicalTrackLength);
    });
  });

  test('formatListeningTime', () {
    expect(formatListeningTime(const Duration(seconds: 30)), 'under 1 min');
    expect(formatListeningTime(const Duration(minutes: 45)), '45 min');
    expect(formatListeningTime(const Duration(minutes: 120)), '2 h');
    expect(formatListeningTime(const Duration(minutes: 192)), '3 h 12 min');
    expect(
      formatListeningTime(const Duration(hours: 140, minutes: 5)),
      '140 h',
    );
  });

  group('ListenHistory', () {
    ListenHistory history(_FakeClient client) => ListenHistory(
      client,
      userName: 'alex',
      apiUrl: ListenBrainzClient.defaultApiUrl,
      wait: (_) async {},
    );

    DateTime at(int ts) =>
        DateTime.fromMillisecondsSinceEpoch(ts * 1000, isUtc: true);

    test('pages back only as far as the period needs', () async {
      final client = _FakeClient([
        for (var ts = 5000; ts > 0; ts -= 1) _listen(ts),
      ]);
      final h = history(client);

      final recent = await h.since(at(4001));
      expect(recent, hasLength(1000));
      expect(client.requests, [null]);

      final more = await h.since(at(2500));
      expect(more, hasLength(2501));
      expect(client.requests, [null, null, 4001, 3001]);
    });

    test('loads everything for all time and picks up new listens', () async {
      final all = [for (var ts = 2500; ts > 0; ts -= 1) _listen(ts)];
      final client = _FakeClient(all);
      final h = history(client);

      expect(await h.since(null), hasLength(2500));
      all.insertAll(0, [_listen(2502), _listen(2501)]);
      final again = await h.since(null);
      expect(again, hasLength(2502));
      expect(again.first.listenedAt, 2502);
    });

    test('waits and retries when rate limited', () async {
      final client = _FakeClient([_listen(1)])..rateLimitOnce = true;
      expect(await history(client).since(null), hasLength(1));
      expect(client.requests, hasLength(2));
    });
  });
}
