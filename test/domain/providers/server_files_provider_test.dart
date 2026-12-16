import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/server_files_provider.dart';
import 'package:optional_features/lidarr.dart';

import '../../provider_container.dart';

class _FakeLidarr extends LidarrClient {
  _FakeLidarr() : super(baseUrl: 'https://lidarr.example', apiKey: 'k');

  final artistList = <LidarrArtist>[];
  final albumsByArtist = <int, List<LidarrAlbum>>{};
  final tracksByAlbum = <int, List<LidarrTrack>>{};
  final unmapped = <LidarrTrackFile>[];
  final monitored = <int, bool>{};
  final deleted = <int>[];
  final monitorCalls = <(List<int>, bool)>[];
  final rescans = <List<String>>[];

  /// Lidarr unmonitoring albums whose files go, as one set up so would.
  var unmonitorOnDelete = false;

  @override
  Future<List<LidarrArtist>> artists() async => artistList;

  @override
  Future<List<LidarrAlbum>> albums({
    int? artistId,
    String? foreignAlbumId,
  }) async => albumsByArtist[artistId] ?? const [];

  @override
  Future<List<LidarrTrack>> tracks({required int albumId}) async =>
      tracksByAlbum[albumId] ?? const [];

  @override
  Future<List<LidarrTrackFile>> unmappedTrackFiles() async => unmapped;

  @override
  Future<void> deleteTrackFile(int trackFileId) async {
    deleted.add(trackFileId);
    if (unmonitorOnDelete) {
      for (final MapEntry(key: album, value: tracks) in tracksByAlbum.entries) {
        if (tracks.any((t) => t.trackFileId == trackFileId)) {
          monitored[album] = false;
        }
      }
    }
  }

  @override
  Future<LidarrAlbum?> album(int id) async => LidarrAlbum(
    id: id,
    foreignAlbumId: 'rg-$id',
    title: '',
    monitored: monitored[id] ?? false,
  );

  @override
  Future<void> setAlbumsMonitored(
    List<int> albumIds, {
    required bool monitored,
  }) async {
    monitorCalls.add((albumIds, monitored));
    for (final id in albumIds) {
      this.monitored[id] = monitored;
    }
  }

  @override
  Future<List<LidarrRootFolder>> rootFolders() async => const [
    LidarrRootFolder(id: 1, path: '/music'),
  ];

  @override
  Future<void> rescanFolders(List<String> folders) async =>
      rescans.add(folders);
}

LibraryItem _song(
  String id,
  String title, {
  int track = 0,
  int? disc,
  String album = 'Kill Em All',
  String artist = 'Metallica',
  Map<String, String> externalIds = const {},
}) => LibraryItem(
  id: id,
  name: title,
  kind: ItemKind.song,
  indexNumber: track,
  discNumber: disc,
  albumId: 'al-$album',
  albumName: album,
  albumArtist: artist,
  externalIds: externalIds,
);

LidarrTrack _track(
  int id,
  String title, {
  int number = 0,
  int medium = 1,
  int file = 0,
  int albumId = 4,
  String? recording,
}) => LidarrTrack(
  id: id,
  title: title,
  albumId: albumId,
  trackNumber: number,
  absoluteTrackNumber: number,
  mediumNumber: medium,
  trackFileId: file,
  hasFile: file > 0,
  foreignRecordingId: recording,
);

void main() {
  group('matching a song to a Lidarr track', () {
    test('by MusicBrainz recording first', () {
      final tracks = [
        _track(
          1,
          'Intro',
          number: 1,
          file: 11,
          recording: 'aaaaaaaa-0000-4000-8000-00000000000a',
        ),
        _track(
          2,
          'Intro',
          number: 2,
          file: 12,
          recording: 'bbbbbbbb-0000-4000-8000-00000000000b',
        ),
      ];
      final song = _song(
        's',
        'Intro',
        track: 9,
        externalIds: const {
          ExternalIdProvider.musicBrainzRecording:
              'bbbbbbbb-0000-4000-8000-00000000000b',
        },
      );
      expect(lidarrTrackFor(song, tracks)?.trackFileId, 12);
    });

    test('by title, told apart by disc and number', () {
      final tracks = [
        _track(1, 'Seemann', number: 5, file: 11),
        _track(2, 'Seemann', number: 5, medium: 2, file: 12),
        _track(3, 'Kill’Em', number: 1, file: 13),
      ];
      expect(
        lidarrTrackFor(
          _song('s', 'Seemann', track: 5, disc: 2),
          tracks,
        )?.trackFileId,
        12,
      );
      expect(
        lidarrTrackFor(_song('s', "Kill 'Em", track: 7), tracks)?.trackFileId,
        13,
      );
      // Two of them and nothing to tell which: no guess.
      expect(lidarrTrackFor(_song('s', 'Seemann'), tracks), isNull);
    });

    test('an edition note counts only where the numbers agree', () {
      final tracks = [_track(1, 'Sonne', number: 3, file: 11)];
      expect(
        lidarrTrackFor(
          _song('s', 'Sonne (Remastered)', track: 3),
          tracks,
        )?.trackFileId,
        11,
      );
      expect(
        lidarrTrackFor(_song('s', 'Sonne (Live)', track: 8), tracks),
        isNull,
      );
    });

    test('albums by title, then without the edition note', () {
      const albums = [
        LidarrAlbum(foreignAlbumId: 'a', title: 'Mutter', id: 1),
        LidarrAlbum(
          foreignAlbumId: 'b',
          title: 'Mutter (Deluxe)',
          id: 2,
          trackFileCount: 3,
        ),
      ];
      expect(lidarrAlbumsTitled('Mutter', albums).map((a) => a.id), [1]);
      expect(
        lidarrAlbumsTitled('Mutter (Special Edition)', albums).map((a) => a.id),
        [2, 1],
      );
    });

    test('artists by MusicBrainz id or by each credited name', () {
      const artists = [
        LidarrArtist(foreignArtistId: 'mb-1', name: 'Земфира', id: 1),
        LidarrArtist(foreignArtistId: 'mb-2', name: 'Noize MC', id: 2),
        LidarrArtist(
          foreignArtistId: 'cccccccc-0000-4000-8000-00000000000c',
          name: 'Other',
          id: 3,
        ),
      ];
      final song = _song('s', 'x', artist: 'Noize MC, Земфира');
      expect(lidarrArtistsFor(song, artists).map((a) => a.id), [1, 2]);
      final tagged = _song(
        's',
        'x',
        artist: 'Someone',
        externalIds: const {
          ExternalIdProvider.musicBrainzAlbumArtist:
              'cccccccc-0000-4000-8000-00000000000c',
        },
      );
      expect(lidarrArtistsFor(tagged, artists).map((a) => a.id), [3]);
    });
  });

  group('matching a song to a file without an album', () {
    const files = [
      LidarrTrackFile(
        id: 1,
        path:
            '/music/Oxxxymiron/miXXXtape I (2012)/'
            'Oxxxymiron - miXXXtape I - 19 - Чертово колесо.flac',
      ),
      LidarrTrackFile(
        id: 2,
        path: '/music/Порнофильмы/В диапазоне/16 - Россия для грустных.flac',
      ),
      LidarrTrackFile(
        id: 3,
        path: '/music/2rbina 2rista/Live/2rbina 2rista - Live - 07 - Song.mp3',
      ),
    ];

    test('artist, album, number and title must all agree', () {
      expect(
        lidarrUnmappedFileFor(
          _song(
            's',
            'Чертово колесо',
            track: 19,
            album: 'miXXXtape I',
            artist: 'Oxxxymiron',
          ),
          files,
        )?.id,
        1,
      );
      expect(
        lidarrUnmappedFileFor(
          _song(
            's',
            'Россия для грустных',
            track: 16,
            album: 'В диапазоне',
            artist: 'Порнофильмы',
          ),
          files,
        )?.id,
        2,
      );
    });

    test('a number elsewhere in the name is not the track number', () {
      expect(
        lidarrUnmappedFileFor(
          _song('s', 'Song', track: 2, album: 'Live', artist: '2rbina 2rista'),
          files,
        ),
        isNull,
      );
      expect(
        lidarrUnmappedFileFor(
          _song('s', 'Song', track: 7, album: 'Live', artist: '2rbina 2rista'),
          files,
        )?.id,
        3,
      );
    });

    test('another album or artist is never taken', () {
      expect(
        lidarrUnmappedFileFor(
          _song(
            's',
            'Чертово колесо',
            track: 19,
            album: 'miXXXtape II',
            artist: 'Oxxxymiron',
          ),
          files,
        ),
        isNull,
      );
      expect(
        lidarrUnmappedFileFor(
          _song(
            's',
            'Чертово колесо',
            track: 19,
            album: 'miXXXtape I',
            artist: 'Someone',
          ),
          files,
        ),
        isNull,
      );
    });
  });

  group('deleting', () {
    late _FakeLidarr lidarr;
    late ProviderContainer container;

    setUp(() {
      lidarr = _FakeLidarr()
        ..artistList.add(
          const LidarrArtist(foreignArtistId: 'mb', name: 'Metallica', id: 1),
        )
        ..albumsByArtist[1] = const [
          LidarrAlbum(
            foreignAlbumId: 'rg',
            title: 'Kill ’Em All',
            id: 4,
            monitored: true,
            trackFileCount: 2,
          ),
        ]
        ..tracksByAlbum[4] = [
          _track(1, 'Hit the Lights', number: 1, file: 4128),
          _track(2, 'The Four Horsemen', number: 2, file: 4129),
          _track(3, 'Motorbreath', number: 3),
        ]
        ..monitored[4] = true;
      container = createProviderContainer(
        overrides: [
          lidarrClientProvider.overrideWithValue(lidarr),
          // No Octo: only Lidarr is asked.
          octoProvider.overrideWith(OctoNotifier.new),
        ],
      );
    });

    test('deletes only the files and keeps the album monitored', () async {
      lidarr.unmonitorOnDelete = true;
      final songs = [
        _song('a', 'Hit the Lights', track: 1),
        _song('b', 'The Four Horsemen', track: 2),
        _song('c', 'Motorbreath', track: 3),
      ];

      final result = await container
          .read(serverFilesProvider)
          .deleteSongs(songs);

      expect(lidarr.deleted, [4128, 4129]);
      expect(result.deleted.map((s) => s.id), ['a', 'b']);
      expect(result.notFound.map((s) => s.id), ['c']);
      expect(lidarr.monitored[4], isTrue);
      expect(lidarr.monitorCalls.single.$1, [4]);
      expect(lidarr.monitorCalls.single.$2, isTrue);
      expect(container.read(deletedServerSongsProvider), {'a', 'b'});
      expect(
        serverDeleteMessage(result, 'Kill ’Em All'),
        'Deleted 2 of 3 files; 1 not found in Lidarr',
      );
    });

    test('monitoring is left alone when Lidarr did not change it', () async {
      await container.read(serverFilesProvider).deleteSongs([
        _song('a', 'Hit the Lights', track: 1),
      ]);

      expect(lidarr.deleted, [4128]);
      expect(lidarr.monitorCalls, isEmpty);
    });

    test('a file without an album is found by its path', () async {
      lidarr.unmapped.add(
        const LidarrTrackFile(
          id: 77,
          path: '/music/Metallica/Garage Inc (1998)/05 - Sabbra Cadabra.flac',
        ),
      );

      final result = await container.read(serverFilesProvider).deleteSongs([
        _song('g', 'Sabbra Cadabra', track: 5, album: 'Garage Inc.'),
      ]);

      expect(lidarr.deleted, [77]);
      expect(
        serverDeleteMessage(result, 'Sabbra Cadabra'),
        'Deleted the file of "Sabbra Cadabra" from the server',
      );
    });

    test('songs not in the library are never deleted', () async {
      final result = await container.read(serverFilesProvider).deleteSongs([
        _song('x', 'Hit the Lights', track: 1).copyWith(octoExternal: true),
      ]);

      expect(lidarr.deleted, isEmpty);
      expect(result.deleted, isEmpty);
    });
  });

  group('downloading', () {
    test('only songs the library lacks; nothing without Octo', () async {
      final lidarr = _FakeLidarr();
      final container = createProviderContainer(
        overrides: [
          lidarrClientProvider.overrideWithValue(lidarr),
          octoProvider.overrideWith(OctoNotifier.new),
        ],
      );
      final files = container.read(serverFilesProvider);

      expect(
        (await files.downloadSongs([_song('a', 'Owned')])).started,
        0,
      );
      final result = await files.downloadSongs([
        _song('x', 'Missing').copyWith(octoExternal: true),
      ]);
      expect(result.started, 0);
      expect(result.failed, 1);
    });

    test('Lidarr is asked to look in its root folders', () async {
      final lidarr = _FakeLidarr();
      final container = createProviderContainer(
        overrides: [lidarrClientProvider.overrideWithValue(lidarr)],
      );

      await container.read(serverFilesProvider).rescan();

      expect(lidarr.rescans, [
        ['/music'],
      ]);
    });
  });
}
