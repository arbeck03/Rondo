import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/todays_playlists_provider.dart';

LibraryItem _song(int i, {String? album, bool cover = true}) => LibraryItem(
  id: 's$i',
  name: 'Song $i',
  kind: ItemKind.song,
  albumId: album ?? 'al$i',
  images: cover ? const ImageRefs(primary: 'x') : const ImageRefs(),
);

void main() {
  test('fetchAllLibrarySongs pages until a short page', () async {
    final starts = <int>[];
    final songs = await fetchAllLibrarySongs((query) async {
      starts.add(query.startIndex);
      final count = query.startIndex >= 1000 ? 120 : query.limit;
      expect(query.fields, contains(ItemField.genres));
      return LibraryPage(
        items: [for (var i = 0; i < count; i++) _song(query.startIndex + i)],
      );
    });
    expect(starts, [0, 500, 1000]);
    expect(songs, hasLength(1120));
  });

  test('fetchAllLibrarySongs stops when a server repeats itself', () async {
    final songs = await fetchAllLibrarySongs(
      (query) async => LibraryPage(
        items: [for (var i = 0; i < 500; i++) _song(i)],
      ),
    );
    expect(songs, hasLength(500));
  });

  test('daily mix ids parse as generated playlists', () {
    final id = EphemeralPlaylistId.dailyMix(
      'daily-2',
      DateTime.utc(2026, 12, 9),
    );
    final parsed = EphemeralPlaylistId.parse(id);
    expect(parsed?.kind, EphemeralPlaylistKind.dailyMix);
    expect(parsed?.key, 'daily-2');
    expect(EphemeralPlaylistId.isGenerated(id), isTrue);
    expect(EphemeralPlaylistId.isInstantMix(id), isFalse);
  });

  test('cover songs come from different albums and have covers', () {
    final cover = coverSongsOf([
      _song(1, album: 'a'),
      _song(2, album: 'a'),
      _song(3, album: 'b', cover: false),
      _song(4, album: 'c'),
      _song(5, album: 'd'),
      _song(6, album: 'e'),
      _song(7, album: 'f'),
    ]);
    expect(cover.map((s) => s.id), ['s1', 's4', 's5', 's6']);
  });
}
