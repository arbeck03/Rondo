import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:optional_features/lidarr.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How far an album Lidarr was asked for has come.
enum WayStage { asked, found, downloading, arrived }

/// An album asked for, or only remembered.
@immutable
class WantedAlbum {
  const WantedAlbum({
    required this.title,
    required this.since,
    this.artist,
    this.year,
    this.catalog,
    this.lidarrId,
    this.stage = WayStage.asked,
    this.arrivedAt,
  });

  factory WantedAlbum.fromJson(Map<String, dynamic> json) => WantedAlbum(
    title: json['title'] as String,
    since: DateTime.parse(json['since'] as String),
    artist: json['artist'] as String?,
    year: (json['year'] as num?)?.toInt(),
    catalog: switch (json['catalog']) {
      final Map<String, dynamic> album => CatalogAlbum.fromJson(album),
      _ => null,
    },
    lidarrId: (json['lidarrId'] as num?)?.toInt(),
    stage: WayStage.values.asNameMap()[json['stage']] ?? WayStage.asked,
    arrivedAt: DateTime.tryParse(json['arrivedAt'] as String? ?? ''),
  );

  final String title;

  /// When it was asked for or remembered.
  final DateTime since;
  final String? artist;
  final int? year;

  /// The album it was chosen as: its cover, and the page to open.
  final CatalogAlbum? catalog;

  /// Lidarr's number for it; null when it is only remembered.
  final int? lidarrId;
  final WayStage stage;
  final DateTime? arrivedAt;

  WantedAlbum copyWith({
    WayStage? stage,
    DateTime? arrivedAt,
    DateTime? since,
    CatalogAlbum? catalog,
  }) => WantedAlbum(
    title: title,
    since: since ?? this.since,
    artist: artist,
    year: year,
    catalog: catalog ?? this.catalog,
    lidarrId: lidarrId,
    stage: stage ?? this.stage,
    arrivedAt: arrivedAt ?? this.arrivedAt,
  );

  Map<String, Object?> toJson() => {
    'title': title,
    'since': since.toIso8601String(),
    'artist': artist,
    'year': year,
    'catalog': catalog?.toJson(),
    'lidarrId': lidarrId,
    'stage': stage.name,
    'arrivedAt': arrivedAt?.toIso8601String(),
  };
}

/// An artist asked for whole, until Lidarr has listed their albums.
typedef WantedArtist = ({int lidarrId, String name, CatalogKey? catalog});

@immutable
class OnTheWay {
  const OnTheWay({
    this.requests = const [],
    this.remembered = const [],
    this.artists = const [],
  });

  factory OnTheWay.fromJson(Map<String, dynamic> json) => OnTheWay(
    requests: _albums(json['requests']),
    remembered: _albums(json['remembered']),
    artists: [
      for (final artist in json['artists'] as List? ?? const [])
        if (artist case {'id': final int id, 'name': final String name})
          (
            lidarrId: id,
            name: name,
            catalog: switch (artist) {
              {'source': final String source, 'key': final String key} => (
                source: source,
                id: key,
              ),
              _ => null,
            },
          ),
    ],
  );

  /// Asked for, the newest first.
  final List<WantedAlbum> requests;
  final List<WantedAlbum> remembered;
  final List<WantedArtist> artists;

  Iterable<WantedAlbum> get waiting =>
      requests.where((album) => album.stage != WayStage.arrived);

  bool get isEmpty => requests.isEmpty && remembered.isEmpty && artists.isEmpty;

  bool remembers(CatalogKey album) =>
      remembered.any((other) => other.catalog?.key == album);

  static List<WantedAlbum> _albums(Object? list) => [
    for (final album in list as List? ?? const [])
      if (album is Map<String, dynamic>) WantedAlbum.fromJson(album),
  ];

  OnTheWay copyWith({
    List<WantedAlbum>? requests,
    List<WantedAlbum>? remembered,
    List<WantedArtist>? artists,
  }) => OnTheWay(
    requests: requests ?? this.requests,
    remembered: remembered ?? this.remembered,
    artists: artists ?? this.artists,
  );

  Map<String, Object?> toJson() => {
    'requests': [for (final album in requests) album.toJson()],
    'remembered': [for (final album in remembered) album.toJson()],
    'artists': [
      for (final artist in artists)
        {
          'id': artist.lidarrId,
          'name': artist.name,
          'source': artist.catalog?.source,
          'key': artist.catalog?.id,
        },
    ],
  };
}

/// What Lidarr said last about an album being downloaded, by Lidarr's number.
final onTheWayProgressProvider = StateProvider<Map<int, LidarrQueueItem>>(
  (ref) => const {},
);

/// What was asked for and what is remembered, kept on the phone for each
/// server and user. Remembering needs no Lidarr.
class OnTheWayNotifier extends Notifier<OnTheWay> {
  /// How long an album stays listed after it arrived.
  static const keptAfterArrival = Duration(days: 7);

  SharedPreferences? _prefs;
  late String _key;

  @override
  OnTheWay build() {
    _prefs = ref.watch(sharedPreferencesProvider).valueOrNull;
    final user = ref.watch(currentUserProvider.select((user) => user?.userId));
    _key = 'on_the_way.${ref.watch(currentServerIdProvider) ?? ''}.$user';
    final stored = _prefs?.getString(_key);
    if (stored == null) return const OnTheWay();
    try {
      final list = OnTheWay.fromJson(
        jsonDecode(stored) as Map<String, dynamic>,
      );
      final now = DateTime.now();
      return list.copyWith(
        requests: [
          for (final album in list.requests)
            if (album.arrivedAt == null ||
                now.difference(album.arrivedAt!) < keptAfterArrival)
              album,
        ],
      );
    } on Object catch (error) {
      debugPrint('[OnTheWay] could not read the list: $error');
      return const OnTheWay();
    }
  }

  void _save(OnTheWay next) {
    state = next;
    _prefs?.setString(_key, jsonEncode(next.toJson())).ignore();
  }

  void remember(CatalogAlbum album) {
    if (state.remembers(album.key)) return;
    _save(
      state.copyWith(
        remembered: [
          WantedAlbum(
            title: album.title,
            since: DateTime.now(),
            artist: album.artistName,
            year: album.releaseDate?.year,
            catalog: album,
          ),
          ...state.remembered,
        ],
      ),
    );
  }

  void forget(CatalogAlbum album) => _save(
    state.copyWith(
      remembered: [
        for (final other in state.remembered)
          if (other.catalog?.key != album.key) other,
      ],
    ),
  );

  /// Lidarr was asked for an album. It is no longer only remembered.
  void asked(
    int lidarrId, {
    required String title,
    String? artist,
    int? year,
    CatalogAlbum? catalog,
  }) {
    final known = _request(lidarrId);
    if (known != null && known.stage != WayStage.arrived) return;
    _save(
      state.copyWith(
        requests: [
          WantedAlbum(
            title: title,
            since: DateTime.now(),
            artist: artist,
            year: year,
            catalog: catalog,
            lidarrId: lidarrId,
          ),
          for (final album in state.requests)
            if (album.lidarrId != lidarrId) album,
        ],
        remembered: [
          for (final album in state.remembered)
            if (catalog == null || album.catalog?.key != catalog.key) album,
        ],
      ),
    );
  }

  void askedAgain(int lidarrId) =>
      _change(lidarrId, (album) => album.copyWith(since: DateTime.now()));

  void askedArtist(int lidarrId, String name, CatalogKey? catalog) => _save(
    state.copyWith(
      artists: [
        for (final artist in state.artists)
          if (artist.lidarrId != lidarrId) artist,
        (lidarrId: lidarrId, name: name, catalog: catalog),
      ],
    ),
  );

  /// Lists the albums Lidarr is getting of [artist], and answers their
  /// numbers. Until Lidarr knows any, the artist stays on the list.
  Future<List<int>> artistAlbums(
    WantedArtist artist,
    List<LidarrAlbum> albums,
  ) async {
    final missing = [
      for (final album in albums)
        if (album.monitored && !album.isDownloaded) album,
    ];
    if (missing.isEmpty && !albums.any((album) => album.isDownloaded)) {
      return const [];
    }
    final pictures = <String, CatalogAlbum>{};
    if (artist.catalog case final key?) {
      try {
        for (final album in await ref.read(catalogAlbumsProvider(key).future)) {
          pictures[normalizeCatalogName(album.title)] = album;
        }
      } on Object {
        // They are listed without a cover.
      }
    }
    // The newest ends up first.
    missing.sort(
      (a, b) => (a.releaseDate ?? DateTime(0)).compareTo(
        b.releaseDate ?? DateTime(0),
      ),
    );
    for (final album in missing) {
      asked(
        album.id,
        title: album.title,
        artist: artist.name,
        year: album.releaseDate?.year,
        catalog: pictures[normalizeCatalogName(album.title)],
      );
    }
    artistGone(artist.lidarrId);
    return [for (final album in missing) album.id];
  }

  void artistGone(int lidarrId) => _save(
    state.copyWith(
      artists: [
        for (final artist in state.artists)
          if (artist.lidarrId != lidarrId) artist,
      ],
    ),
  );

  /// What Lidarr answered about [album], and its place in the queue.
  void checked(LidarrAlbum album, LidarrQueueItem? queued) {
    final known = _request(album.id);
    if (known == null) return;
    final progress = {...ref.read(onTheWayProgressProvider)}..remove(album.id);
    if (queued != null && !album.isDownloaded) progress[album.id] = queued;
    ref.read(onTheWayProgressProvider.notifier).state = progress;
    final stage = album.isDownloaded
        ? WayStage.arrived
        : queued == null
        ? WayStage.asked
        : queued.isWaiting
        ? WayStage.found
        : WayStage.downloading;
    if (stage == known.stage) return;
    _change(
      album.id,
      (album) => album.copyWith(
        stage: stage,
        arrivedAt: stage == WayStage.arrived ? DateTime.now() : null,
      ),
    );
  }

  /// Lidarr no longer has the album, or it need not be listed any more.
  void gone(int lidarrId) {
    if (_request(lidarrId) == null) return;
    _save(
      state.copyWith(
        requests: [
          for (final album in state.requests)
            if (album.lidarrId != lidarrId) album,
        ],
      ),
    );
  }

  WantedAlbum? _request(int lidarrId) =>
      state.requests.where((album) => album.lidarrId == lidarrId).firstOrNull;

  void _change(int lidarrId, WantedAlbum Function(WantedAlbum) change) {
    if (_request(lidarrId) == null) return;
    _save(
      state.copyWith(
        requests: [
          for (final album in state.requests)
            album.lidarrId == lidarrId ? change(album) : album,
        ],
      ),
    );
  }
}

final onTheWayProvider = NotifierProvider<OnTheWayNotifier, OnTheWay>(
  OnTheWayNotifier.new,
);

/// The library's copy of an album that arrived, or null while the server
/// hasn't added it.
Future<LibraryItem?> findArrivedAlbum(WidgetRef ref, WantedAlbum album) async {
  final found = await ref
      .read(mediaServerClientProvider)
      .searchAlbums(SearchQuery(term: album.title));
  final title = normalizeCatalogName(catalogEditionlessTitle(album.title));
  final artist = normalizeCatalogName(album.artist ?? '');
  return found.items
      .where(
        (item) =>
            normalizeCatalogName(catalogEditionlessTitle(item.name)) == title &&
            (artist.isEmpty ||
                normalizeCatalogName(item.albumArtist ?? item.artistLabel) ==
                    artist),
      )
      .firstOrNull;
}

/// Whether a catalogue album is remembered.
final AutoDisposeProviderFamily<bool, CatalogKey> isRememberedProvider =
    Provider.autoDispose.family<bool, CatalogKey>(
      (ref, album) => ref.watch(onTheWayProvider).remembers(album),
    );
