import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/core/smart_playlists/smart_presets.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/domain/providers/user_playlists_provider.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_playlists_notifier.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_items.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Finds what a rule can name: genres, artists, albums, playlists, formats.
typedef RuleSearch = Future<List<RuleRef>> Function(String query);

/// Makes a playlist that fills itself by rules.
Future<SmartPlaylist?> newRulesPlaylist(BuildContext context) =>
    showDeskDialog<SmartPlaylist>(
      context,
      builder: (context) => const RulesEditor(),
    );

/// Changes the rules of [existing].
Future<SmartPlaylist?> showRulesEditor(
  BuildContext context,
  SmartPlaylist existing,
) => showDeskDialog<SmartPlaylist>(
  context,
  builder: (context) => RulesEditor(existing: existing),
);

/// A new playlist that starts from [rules].
Future<SmartPlaylist?> showNewRules(BuildContext context, SmartRules rules) =>
    showDeskDialog<SmartPlaylist>(
      context,
      builder: (context) => RulesEditor(start: rules),
    );

enum _Limit { none, songs, minutes }

/// The rules on the left and the songs that match them now on the right.
class RulesEditor extends ConsumerStatefulWidget {
  const RulesEditor({this.existing, this.start, super.key});

  final SmartPlaylist? existing;

  /// Rules a new playlist starts from.
  final SmartRules? start;

  @override
  ConsumerState<RulesEditor> createState() => _RulesEditorState();
}

class _RulesEditorState extends ConsumerState<RulesEditor> {
  static const _previewDelay = Duration(milliseconds: 700);
  static const _codecs = [
    'flac',
    'alac',
    'mp3',
    'aac',
    'opus',
    'vorbis',
    'wav',
    'aiff',
    'wma',
    'dsd',
  ];

  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late SmartRules _rules =
      widget.existing?.rules ??
      widget.start ??
      SmartRules(
        root: RuleGroup(children: [SmartRule.initial(SmartField.genre)]),
        maxSongs: 100,
      );
  late SmartRefresh _refresh = widget.existing?.refresh ?? SmartRefresh.daily;
  late _Limit _limit = _limitOf(_rules);

  SmartResult? _preview;
  int? _scanned;
  Object? _previewError;
  var _previewRunning = false;
  var _previewAgain = false;
  Timer? _previewTimer;
  String? _error;
  var _busy = false;

  bool get _creating => widget.existing == null;

  bool get _hasRules => _rules.root.allRules.isNotEmpty;

  bool get _limitMissing => switch (_limit) {
    _Limit.none => false,
    _Limit.songs => (_rules.maxSongs ?? 0) < 1,
    _Limit.minutes => (_rules.maxMinutes ?? 0) < 1,
  };

  bool get _canSave =>
      !_busy &&
      _name.text.trim().isNotEmpty &&
      _hasRules &&
      _rules.isValid &&
      !_limitMissing;

  static _Limit _limitOf(SmartRules rules) => rules.maxMinutes != null
      ? _Limit.minutes
      : rules.maxSongs != null
      ? _Limit.songs
      : _Limit.none;

  @override
  void initState() {
    super.initState();
    _schedulePreview(immediately: true);
  }

  @override
  void dispose() {
    _previewTimer?.cancel();
    _name.dispose();
    super.dispose();
  }

  void _setRules(SmartRules next) {
    setState(() => _rules = next);
    _schedulePreview();
  }

  void _setChildren(List<RuleNode> children) => _setRules(
    _rules.copyWith(root: _rules.root.copyWith(children: children)),
  );

  void _schedulePreview({bool immediately = false}) {
    _previewTimer?.cancel();
    _previewTimer = Timer(
      immediately ? Duration.zero : _previewDelay,
      () => unawaited(_runPreview()),
    );
  }

  Future<void> _runPreview() async {
    if (_previewRunning) {
      _previewAgain = true;
      return;
    }
    final rules = _rules;
    if (!_hasRules || !rules.isValid) {
      setState(() {
        _preview = null;
        _previewError = null;
      });
      return;
    }
    setState(() {
      _previewRunning = true;
      _scanned = null;
    });
    try {
      final result = await ref
          .read(smartPlaylistRefresherProvider)
          .preview(
            rules,
            playlistId: widget.existing?.id,
            onProgress: (scanned) {
              if (mounted) setState(() => _scanned = scanned);
            },
          );
      if (!mounted) return;
      setState(() {
        if (identical(rules, _rules)) _preview = result;
        _previewError = null;
      });
    } on Object catch (error) {
      if (mounted) setState(() => _previewError = error);
    } finally {
      if (mounted) setState(() => _previewRunning = false);
      if (_previewAgain && mounted) {
        _previewAgain = false;
        unawaited(_runPreview());
      }
    }
  }

  void _applyPreset(SmartPreset preset) {
    final name = _name.text.trim();
    if (name.isEmpty || smartPresets.any((other) => other.name == name)) {
      _name.text = preset.name;
    }
    _limit = _limitOf(preset.rules);
    _setRules(preset.rules);
  }

  RuleSearch _searchFor(SmartField field) {
    final client = ref.read(mediaServerClientProvider);
    final libraryId = ref.read(currentLibraryProvider).valueOrNull?.id;
    bool matches(String name, String query) =>
        name.toLowerCase().contains(query.toLowerCase());
    List<RuleRef> refs(Iterable<LibraryItem> items) => [
      for (final item in items) RuleRef(id: item.id, name: item.name),
    ];

    return switch (field) {
      SmartField.genre => (query) async {
        final page = await client.getGenres(
          LibraryQuery(libraryId: libraryId, limit: 1000),
        );
        return refs(page.items.where((genre) => matches(genre.name, query)));
      },
      SmartField.artist || SmartField.albumArtist => (query) async {
        final page = query.isEmpty
            ? await client.getArtists(
                LibraryQuery(libraryId: libraryId, limit: 50),
              )
            : await client.searchArtists(
                SearchQuery(term: query, libraryId: libraryId, limit: 50),
              );
        return refs(page.items);
      },
      SmartField.album => (query) async {
        final page = query.isEmpty
            ? await client.getAlbums(
                LibraryQuery(
                  libraryId: libraryId,
                  limit: 50,
                  sort: ItemSort.dateCreated,
                  direction: SortDirection.descending,
                ),
              )
            : await client.searchAlbums(
                SearchQuery(term: query, libraryId: libraryId, limit: 50),
              );
        return refs(page.items);
      },
      SmartField.playlist => (query) async {
        final server = await client.getPlaylists(
          const LibraryQuery(limit: 500),
        );
        return refs(
          [
            ...ref.read(userPlaylistsProvider),
            ...ref.read(smartPlaylistItemsProvider),
            ...server.items,
          ].where(
            (playlist) =>
                playlist.id != widget.existing?.id &&
                matches(playlist.name, query),
          ),
        );
      },
      SmartField.codec => (query) async => [
        for (final codec in _codecs)
          if (matches(codec, query))
            RuleRef(id: codec, name: codec.toUpperCase()),
      ],
      _ => (_) async => const [],
    };
  }

  /// "Every time" playlists can't keep a download up to date: asks what to do
  /// with the one there is. False when the change is called off.
  Future<bool> _settleDownload(SmartPlaylist playlist) async {
    final downloaded = await ref
        .read(downloadDatabaseProvider)
        .isPlaylistDownloaded(playlist.id);
    if (!downloaded) return true;
    if (!mounted) return false;
    final s = S.of(context);
    final keep = await showDeskDialog<bool>(
      context,
      builder: (context) => DeskDialog(
        width: 480,
        icon: DeskIcons.download,
        title: s.keepTheDownload,
        message: s.keepTheDownloadHint(playlist.name),
        actions: [
          PillButton(
            label: s.cancel,
            height: 44,
            onPressed: () => Navigator.of(context).pop(),
          ),
          PillButton(
            label: s.removeDownload,
            height: 44,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          PillButton(
            label: s.keepDownload,
            height: 44,
            style: PillStyle.primary,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (keep == null) return false;
    if (!keep) {
      await ref.read(downloadManagerProvider).deletePlaylist(playlist.id);
    }
    return true;
  }

  Future<void> _save() async {
    if (!_canSave) return;
    final s = S.of(context);
    final existing = widget.existing;
    if (existing != null &&
        _refresh == SmartRefresh.live &&
        existing.refresh != SmartRefresh.live &&
        !await _settleDownload(existing)) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final notifier = ref.read(smartPlaylistsProvider.notifier);
    final name = _name.text.trim();
    try {
      final saved = existing == null
          ? await notifier.create(name: name, rules: _rules, refresh: _refresh)
          : await notifier.edit(
              existing.id,
              name: name,
              rules: _rules,
              refresh: _refresh,
            );
      if (existing == null) {
        await ref
            .read(playlistCoversProvider.notifier)
            .save(
              saved.id,
              PlaylistCoverDesign.initial(
                saved.name,
                seed: saved.id.hashCode,
              ).copyWith(icon: () => 'sparkle'),
            )
            .catchError((Object _) {});
      }
      if (mounted) Navigator.of(context).pop(saved);
    } on SmartPlaylistCycle {
      _fail(s.rulesUseThisPlaylist);
    } on InvalidSmartRules {
      _fail(s.rulesIncomplete);
    } on Object catch (error) {
      debugPrint('[SmartPlaylists] save failed: $error');
      _fail(s.couldNotSaveRules);
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final title = _creating ? s.playlistWithRules : s.changeTheRules;
    final size = MediaQuery.sizeOf(context);
    return Center(
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        label: title,
        explicitChildNodes: true,
        child: Container(
          width: 940,
          constraints: BoxConstraints(maxHeight: size.height - 48),
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(DeskRadius.dialog),
            border: Border.all(color: palette.divider),
            boxShadow: DeskShadow.floating(palette),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _titleRow(s, palette),
                if (_error case final error?) ...[
                  const SizedBox(height: 10),
                  DeskErrorLine(error),
                ],
                const SizedBox(height: 20),
                Flexible(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 36,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (_creating) _presets(s, palette),
                              ..._ruleList(s),
                              const SizedBox(height: 26),
                              _shape(s, palette),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 300,
                        child: SingleChildScrollView(child: _matches(s)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _titleRow(S s, AppPalette palette) {
    final style = DeskText.pageTitle.copyWith(
      fontSize: 26,
      letterSpacing: -0.78,
      color: palette.text,
    );
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: Semantics(
            label: s.playlistName,
            child: TextField(
              controller: _name,
              autofocus: _creating,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => unawaited(_save()),
              style: style,
              cursorColor: palette.accent,
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                hintText: s.playlistName,
                hintStyle: style.copyWith(color: palette.muted),
                contentPadding: const EdgeInsets.symmetric(vertical: 4),
                enabledBorder: InputBorder.none,
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: palette.accent, width: 1.5),
                ),
              ),
            ),
          ),
        ),
        PillButton(
          label: s.cancel,
          height: 40,
          onPressed: () => Navigator.of(context).pop(),
        ),
        PillButton(
          label: _creating ? s.create : s.save,
          height: 40,
          style: PillStyle.primary,
          onPressed: _canSave ? () => unawaited(_save()) : null,
        ),
      ],
    );
  }

  Widget _presets(S s, AppPalette palette) {
    final ratings = ref.watch(serverCapabilitiesProvider).ratings;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Wrap(
        spacing: 14,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            s.startFrom,
            style: DeskText.menu.copyWith(color: palette.muted),
          ),
          for (final preset in smartPresets)
            if (!preset.needsRatings || ratings)
              QuietButton(
                label: preset.name,
                onPressed: () => _applyPreset(preset),
              ),
        ],
      ),
    );
  }

  List<SmartField> get _fields => [
    for (final field in SmartField.values)
      if (field != SmartField.rating ||
          ref.watch(serverCapabilitiesProvider).ratings)
        field,
  ];

  List<Widget> _ruleList(S s) {
    final children = _rules.root.children;
    final fields = _fields;
    return [
      _MatchLine(
        match: _rules.root.match,
        onChanged: (match) => _setRules(
          _rules.copyWith(root: _rules.root.copyWith(match: match)),
        ),
      ),
      const SizedBox(height: 14),
      for (final (index, node) in children.indexed)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: switch (node) {
            SmartRule() => _RuleRow(
              rule: node,
              fields: fields,
              searchFor: _searchFor,
              onChanged: (next) => _setChildren([...children]..[index] = next),
              onRemove: () => _setChildren([...children]..removeAt(index)),
            ),
            RuleGroup() => _GroupBox(
              group: node,
              fields: fields,
              searchFor: _searchFor,
              onChanged: (next) => _setChildren([...children]..[index] = next),
              onRemove: () => _setChildren([...children]..removeAt(index)),
            ),
          },
        ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          PillButton(
            label: s.addRule,
            icon: DeskIcons.plus,
            onPressed: () => _setChildren([
              ...children,
              SmartRule.initial(SmartField.genre),
            ]),
          ),
          PillButton(
            label: s.groupOfRules,
            icon: DeskIcons.plus,
            onPressed: () => _setChildren([
              ...children,
              RuleGroup(
                match: _rules.root.match == RuleMatch.all
                    ? RuleMatch.any
                    : RuleMatch.all,
                children: [SmartRule.initial(SmartField.genre)],
              ),
            ]),
          ),
        ],
      ),
    ];
  }

  Widget _shape(S s, AppPalette palette) {
    final sort = _rules.sort;
    final linked = ref.watch(linkSignedInProvider);
    final ratings = ref.watch(serverCapabilitiesProvider).ratings;
    Widget part(String label, List<Widget> fields) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text(
          label,
          style: DeskText.menu.copyWith(
            fontWeight: FontWeight.w400,
            color: palette.muted,
          ),
        ),
        ...fields,
      ],
    );
    return Wrap(
      spacing: 24,
      runSpacing: 18,
      children: [
        SizedBox(
          width: 240,
          child: part(s.order, [
            DeskChoice<SmartSortField>(
              label: s.order,
              width: 200,
              value: sort.field,
              options: {
                for (final field in SmartSortField.values)
                  if (field != SmartSortField.rating ||
                      field == sort.field ||
                      ratings)
                    field: smartSortLabel(field, linked: linked),
              },
              onChanged: (field) => _setRules(
                _rules.copyWith(
                  sort: SmartSort(
                    field,
                    descending:
                        field != SmartSortField.title &&
                        field != SmartSortField.artist &&
                        field != SmartSortField.album,
                  ),
                ),
              ),
            ),
            if (sort.field != SmartSortField.random)
              DeskChoice<bool>(
                label: s.direction,
                width: 200,
                value: sort.descending,
                options: {true: s.highestFirst, false: s.lowestFirst},
                onChanged: (descending) => _setRules(
                  _rules.copyWith(
                    sort: SmartSort(
                      sort.field,
                      descending: descending,
                      window: sort.window,
                    ),
                  ),
                ),
              ),
          ]),
        ),
        SizedBox(
          width: 240,
          child: part(s.atMost, [
            Row(
              spacing: 8,
              children: [
                DeskChoice<_Limit>(
                  label: s.atMost,
                  width: _limit == _Limit.none ? 200 : 130,
                  value: _limit,
                  options: {
                    _Limit.none: s.noLimit,
                    _Limit.songs: s.songs,
                    _Limit.minutes: s.minutesWord,
                  },
                  onChanged: (option) {
                    _limit = option;
                    _setRules(
                      _rules.copyWith(
                        maxSongs: () => option == _Limit.songs ? 100 : null,
                        maxMinutes: () => option == _Limit.minutes ? 120 : null,
                      ),
                    );
                  },
                ),
                if (_limit != _Limit.none)
                  _NumberField(
                    label: _limit == _Limit.songs ? s.songs : s.minutesWord,
                    width: 80,
                    value: _limit == _Limit.songs
                        ? _rules.maxSongs
                        : _rules.maxMinutes,
                    invalid: _limitMissing,
                    onChanged: (value) => _setRules(
                      _limit == _Limit.songs
                          ? _rules.copyWith(maxSongs: () => value?.toInt())
                          : _rules.copyWith(maxMinutes: () => value?.toInt()),
                    ),
                  ),
              ],
            ),
          ]),
        ),
        SizedBox(
          width: 240,
          child: part(s.fromOneArtist, [
            Row(
              spacing: 8,
              children: [
                DeskChoice<bool>(
                  label: s.fromOneArtist,
                  width: _rules.maxPerArtist == null ? 200 : 130,
                  value: _rules.maxPerArtist != null,
                  options: {false: s.noLimit, true: s.atMost},
                  onChanged: (on) => _setRules(
                    _rules.copyWith(maxPerArtist: () => on ? 3 : null),
                  ),
                ),
                if (_rules.maxPerArtist != null)
                  _NumberField(
                    label: s.fromOneArtist,
                    width: 80,
                    value: _rules.maxPerArtist == 0
                        ? null
                        : _rules.maxPerArtist,
                    invalid: _rules.maxPerArtist == 0,
                    onChanged: (value) => _setRules(
                      // Nought is "not filled in yet", which can't be saved.
                      _rules.copyWith(maxPerArtist: () => value?.toInt() ?? 0),
                    ),
                  ),
              ],
            ),
          ]),
        ),
        SizedBox(
          width: 240,
          child: part(s.updates, [
            DeskChoice<SmartRefresh>(
              label: s.updates,
              width: 200,
              value: _refresh,
              options: {
                for (final refresh in SmartRefresh.values)
                  refresh: refreshText(s, refresh),
              },
              onChanged: (refresh) => setState(() => _refresh = refresh),
            ),
          ]),
        ),
      ],
    );
  }

  /// The songs that match now, checked while the rules change.
  Widget _matches(S s) {
    final palette = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final quiet = DeskText.caption.copyWith(color: palette.muted);
    if (!_hasRules) return Text(s.addRuleToSee, style: quiet);
    if (!_rules.isValid) return Text(s.finishRulesToSee, style: quiet);
    final preview = _preview;
    final length = preview?.songs.fold(
      Duration.zero,
      (total, song) => total + song.duration,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (preview != null) ...[
          Text(
            preview.truncated
                ? s.atLeastMatchNow(preview.matched)
                : s.songsMatchNow(preview.matched),
            style: DeskText.sectionTitle.copyWith(
              fontSize: 17,
              color: palette.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            [
              if (preview.songs.length != preview.matched)
                s.songsKept(preview.songs.length),
              if (length! > Duration.zero) ItemText.length(s, length),
            ].join(', '),
            style: quiet,
          ),
        ],
        if (_previewRunning)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              spacing: 8,
              children: [
                SizedBox.square(
                  dimension: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    color: palette.muted,
                  ),
                ),
                Expanded(
                  child: Text(
                    switch (_scanned) {
                      final scanned? => s.checkedSongs(scanned),
                      null => s.checkingLibrary,
                    },
                    style: quiet,
                  ),
                ),
              ],
            ),
          )
        else if (_previewError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: DeskErrorLine(s.couldNotCheckLibrary),
          ),
        if (preview != null) ...[
          const SizedBox(height: 10),
          for (final song in preview.songs.take(5))
            DeskMediaRow(
              title: song.name,
              subtitle: ItemText.artist(song),
              image: images.itemImageOrNull(song, size: 132),
              trailing: Text(
                formatDuration(song.duration),
                style: DeskText.menu.copyWith(
                  fontWeight: FontWeight.w400,
                  color: palette.muted,
                ),
              ),
            ),
          if (preview.truncated)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(s.smartTruncated, style: quiet),
            ),
        ],
      ],
    );
  }
}

/// "Songs that match all of these".
class _MatchLine extends StatelessWidget {
  const _MatchLine({required this.match, required this.onChanged});

  final RuleMatch match;
  final ValueChanged<RuleMatch> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final style = DeskText.body.copyWith(
      fontWeight: FontWeight.w400,
      color: AppPalette.from(context).text,
    );
    return Wrap(
      spacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(s.songsThatMatch, style: style),
        DeskChoice<RuleMatch>(
          label: s.songsThatMatch,
          width: 84,
          value: match,
          options: {RuleMatch.all: s.matchAll, RuleMatch.any: s.matchAny},
          onChanged: onChanged,
        ),
        Text(s.ofThese, style: style),
      ],
    );
  }
}

/// Rules of their own, matched as one: "any of these" within "all of these".
class _GroupBox extends StatelessWidget {
  const _GroupBox({
    required this.group,
    required this.fields,
    required this.searchFor,
    required this.onChanged,
    required this.onRemove,
  });

  final RuleGroup group;
  final List<SmartField> fields;
  final RuleSearch Function(SmartField field) searchFor;
  final ValueChanged<RuleGroup> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final rules = group.children.whereType<SmartRule>().toList();
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 0, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(
                child: _MatchLine(
                  match: group.match,
                  onChanged: (match) => onChanged(group.copyWith(match: match)),
                ),
              ),
              DeskIconButton(
                icon: DeskIcons.close,
                iconSize: 16,
                label: s.removeGroup,
                onPressed: onRemove,
              ),
            ],
          ),
          for (final (index, rule) in rules.indexed)
            _RuleRow(
              rule: rule,
              fields: fields,
              searchFor: searchFor,
              onChanged: (next) => onChanged(
                group.copyWith(children: [...rules]..[index] = next),
              ),
              onRemove: () => onChanged(
                group.copyWith(children: [...rules]..removeAt(index)),
              ),
            ),
          PillButton(
            label: s.addRule,
            icon: DeskIcons.plus,
            onPressed: () => onChanged(
              group.copyWith(
                children: [...rules, SmartRule.initial(SmartField.genre)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One rule: what to look at, how, and the value.
class _RuleRow extends ConsumerWidget {
  const _RuleRow({
    required this.rule,
    required this.fields,
    required this.searchFor,
    required this.onChanged,
    required this.onRemove,
  });

  final SmartRule rule;
  final List<SmartField> fields;
  final RuleSearch Function(SmartField field) searchFor;
  final ValueChanged<SmartRule> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final linked = ref.watch(linkSignedInProvider);
    return Row(
      spacing: 8,
      children: [
        DeskChoice<SmartField>(
          label: s.ruleField,
          value: rule.field,
          options: {
            for (final field in {...fields, rule.field})
              field: smartFieldLabel(field, linked: linked),
          },
          onChanged: (field) => onChanged(SmartRule.initial(field)),
        ),
        DeskChoice<RuleOperator>(
          label: s.ruleTest,
          width: 128,
          value: rule.operator,
          options: {
            for (final operator in RuleOperator.values)
              if (operator == rule.operator ||
                  operatorsFor(rule.field).contains(operator))
                operator: smartOperatorLabel(rule.field, operator),
          },
          onChanged: (operator) => onChanged(rule.withOperator(operator)),
        ),
        Expanded(child: _value(context, s)),
        DeskIconButton(
          icon: DeskIcons.close,
          iconSize: 16,
          label: s.removeRule,
          onPressed: onRemove,
        ),
      ],
    );
  }

  Widget _value(BuildContext context, S s) {
    final label = smartFieldLabel(rule.field);
    switch (rule.operator) {
      case RuleOperator.isAnyOf || RuleOperator.isNoneOf:
        return _RefField(
          label: s.valueFor(label),
          refs: rule.refs,
          onPressed: () async {
            final picked = await showDeskDialog<List<RuleRef>>(
              context,
              builder: (context) => _RefPicker(
                title: label,
                search: searchFor(rule.field),
                selected: rule.refs,
              ),
            );
            if (picked != null) onChanged(rule.copyWith(refs: picked));
          },
        );
      case RuleOperator.equals when rule.field == SmartField.title:
      case RuleOperator.contains || RuleOperator.notContains:
        return _ValueField(
          label: s.valueFor(label),
          value: rule.text ?? '',
          invalid: !rule.isValid,
          onChanged: (text) => onChanged(rule.copyWith(text: () => text)),
        );
      case RuleOperator.equals ||
          RuleOperator.greaterThan ||
          RuleOperator.lessThan:
        return _line([
          _number(
            s,
            rule.number,
            (value) => rule.copyWith(number: () => value),
          ),
          ..._window(context, s),
        ]);
      case RuleOperator.between:
        return _line([
          _number(
            s,
            rule.number,
            (value) => rule.copyWith(number: () => value),
          ),
          _word(context, s.and),
          _number(s, rule.upper, (value) => rule.copyWith(upper: () => value)),
          ..._window(context, s),
        ]);
      case RuleOperator.inLast || RuleOperator.notInLast:
        return _line(_period(s));
      case RuleOperator.isEmpty ||
          RuleOperator.isNotEmpty ||
          RuleOperator.isTrue ||
          RuleOperator.isFalse:
        return const SizedBox(height: 40);
    }
  }

  Widget _line(List<Widget> children) => Wrap(
    spacing: 8,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );

  Widget _word(BuildContext context, String text) => Text(
    text,
    style: DeskText.menu.copyWith(
      fontWeight: FontWeight.w400,
      color: AppPalette.from(context).muted,
    ),
  );

  Widget _number(S s, num? value, SmartRule Function(num? value) update) {
    final label = s.valueFor(smartFieldLabel(rule.field));
    if (rule.field == SmartField.rating) {
      return DeskChoice<int>(
        label: label,
        width: 110,
        value: (value ?? 3).toInt().clamp(1, 5),
        options: {
          for (var star = 1; star <= 5; star++) star: s.starCount(star),
        },
        onChanged: (stars) => onChanged(update(stars)),
      );
    }
    final minutes = rule.field == SmartField.duration;
    return _NumberField(
      label: label,
      width: 84,
      suffix: minutes ? s.minutesUnit : null,
      value: value == null || !minutes ? value : value / 60,
      invalid: !rule.isValid,
      decimals: minutes,
      onChanged: (next) => onChanged(
        update(next == null || !minutes ? next : next * 60),
      ),
    );
  }

  List<Widget> _window(BuildContext context, S s) =>
      rule.field == SmartField.recentPlays
      ? [_word(context, s.timesInTheLast), ..._period(s)]
      : const [];

  List<Widget> _period(S s) {
    final period = rule.period ?? RulePeriod.month;
    return [
      _NumberField(
        label: s.valueFor(smartFieldLabel(rule.field)),
        width: 70,
        value: period.amount == 0 ? null : period.amount,
        invalid: period.amount < 1,
        onChanged: (value) => onChanged(
          rule.copyWith(
            period: () => RulePeriod(value?.toInt() ?? 0, period.unit),
          ),
        ),
      ),
      DeskChoice<PeriodUnit>(
        label: s.periodUnit,
        width: 110,
        value: period.unit,
        options: {
          for (final unit in PeriodUnit.values) unit: periodUnitLabel(unit),
        },
        onChanged: (unit) => onChanged(
          rule.copyWith(period: () => RulePeriod(period.amount, unit)),
        ),
      ),
    ];
  }
}

/// What a rule names, such as three genres; opens the picker.
class _RefField extends StatelessWidget {
  const _RefField({
    required this.label,
    required this.refs,
    required this.onPressed,
  });

  final String label;
  final List<RuleRef> refs;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final names = refs.map((ref) => ref.name).join(', ');
    return DeskPressable(
      onPressed: onPressed,
      radius: 14,
      label: refs.isEmpty ? label : '$label: $names',
      builder: (context, hovered) => Container(
        height: 40,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: hovered
              ? Color.alphaBlend(hoverFill(palette), palette.raised)
              : palette.raised,
          borderRadius: BorderRadius.circular(14),
          border: refs.isEmpty
              ? Border.all(color: palette.error, width: 1.5)
              : null,
        ),
        child: Text(
          refs.isEmpty ? s.choose : names,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: DeskText.menu.copyWith(
            color: refs.isEmpty ? palette.muted : palette.text,
          ),
        ),
      ),
    );
  }
}

/// A 40 px field that reports as you type and follows [value] from outside.
class _ValueField extends StatefulWidget {
  const _ValueField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.invalid = false,
    this.numeric = false,
    this.decimals = false,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final bool invalid;
  final bool numeric;
  final bool decimals;

  @override
  State<_ValueField> createState() => _ValueFieldState();
}

class _ValueFieldState extends State<_ValueField> {
  late final _controller = TextEditingController(text: widget.value);
  late String _reported = widget.value;

  @override
  void didUpdateWidget(_ValueField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A preset, or the rule after a removed one: not what was typed here.
    if (widget.value != oldWidget.value &&
        widget.value != _reported &&
        num.tryParse(widget.value) != num.tryParse(_controller.text)) {
      _controller.text = widget.value;
    } else if (!widget.numeric &&
        widget.value != oldWidget.value &&
        widget.value != _controller.text) {
      _controller.text = widget.value;
    }
    _reported = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: 1.5),
    );
    return SizedBox(
      height: 40,
      child: Semantics(
        label: widget.label,
        child: TextField(
          controller: _controller,
          onChanged: (text) {
            _reported = text;
            widget.onChanged(text);
          },
          inputFormatters: [
            if (widget.numeric)
              FilteringTextInputFormatter.allow(
                RegExp(widget.decimals ? '[0-9.]' : '[0-9]'),
              ),
          ],
          style: DeskText.menu.copyWith(color: palette.text),
          cursorColor: palette.accent,
          decoration: InputDecoration(
            filled: true,
            fillColor: palette.raised,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 11,
            ),
            enabledBorder: border(
              widget.invalid ? palette.error : palette.raised,
            ),
            focusedBorder: border(
              widget.invalid ? palette.error : palette.accent,
            ),
          ),
        ),
      ),
    );
  }
}

/// A short number field, with its unit after it.
class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.width,
    required this.value,
    required this.onChanged,
    this.invalid = false,
    this.decimals = false,
    this.suffix,
  });

  final String label;
  final double width;
  final num? value;
  final ValueChanged<num?> onChanged;
  final bool invalid;
  final bool decimals;
  final String? suffix;

  static String _text(num? value) => switch (value) {
    null => '',
    final value when value == value.roundToDouble() => '${value.toInt()}',
    final value => value.toStringAsFixed(1),
  };

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      SizedBox(
        width: width,
        child: _ValueField(
          label: label,
          value: _text(value),
          invalid: invalid,
          numeric: true,
          decimals: decimals,
          onChanged: (text) => onChanged(num.tryParse(text)),
        ),
      ),
      if (suffix case final suffix?)
        Text(
          suffix,
          style: DeskText.menu.copyWith(
            fontWeight: FontWeight.w400,
            color: AppPalette.from(context).muted,
          ),
        ),
    ],
  );
}

/// Finds and ticks what a rule names.
class _RefPicker extends StatefulWidget {
  const _RefPicker({
    required this.title,
    required this.search,
    required this.selected,
  });

  final String title;
  final RuleSearch search;
  final List<RuleRef> selected;

  @override
  State<_RefPicker> createState() => _RefPickerState();
}

class _RefPickerState extends State<_RefPicker> {
  late final List<RuleRef> _selected = [...widget.selected];
  final _query = TextEditingController();
  List<RuleRef> _results = const [];
  var _loading = true;
  var _failed = false;
  var _generation = 0;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    unawaited(_load(''));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _changed(String query) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => unawaited(_load(query.trim())),
    );
  }

  Future<void> _load(String query) async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final results = await widget.search(query);
      if (!mounted || generation != _generation) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } on Object {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _toggle(RuleRef ref) => setState(() {
    if (!_selected.remove(ref)) _selected.add(ref);
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final shown = [
      ..._selected,
      for (final ref in _results)
        if (!_selected.contains(ref)) ref,
    ];
    return DeskDialog(
      title: widget.title,
      width: 460,
      actions: [
        PillButton(
          label: s.cancel,
          height: 44,
          onPressed: () => Navigator.of(context).pop(),
        ),
        PillButton(
          label: s.done,
          height: 44,
          style: PillStyle.primary,
          onPressed: () => Navigator.of(context).pop(_selected),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          DeskFilterField(
            hint: s.searchWord,
            controller: _query,
            width: double.infinity,
            height: 40,
            autofocus: true,
            onChanged: _changed,
          ),
          SizedBox(
            height: 320,
            child: shown.isEmpty
                ? Center(
                    child: _loading
                        ? CircularProgressIndicator(color: palette.muted)
                        : Text(
                            _failed ? s.couldNotLoadList : s.nothingFound,
                            style: DeskText.menu.copyWith(color: palette.muted),
                          ),
                  )
                : ListView.builder(
                    itemCount: shown.length,
                    itemExtent: 40,
                    itemBuilder: (context, index) {
                      final ref = shown[index];
                      final checked = _selected.contains(ref);
                      return DeskPressable(
                        label: ref.name,
                        selected: checked,
                        radius: 12,
                        onPressed: () => _toggle(ref),
                        builder: (context, hovered) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: hovered ? hoverFill(palette) : null,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            spacing: 10,
                            children: [
                              Expanded(
                                child: Text(
                                  ref.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DeskText.menu.copyWith(
                                    color: checked
                                        ? palette.accent
                                        : palette.text,
                                  ),
                                ),
                              ),
                              if (checked)
                                DeskIcon(
                                  DeskIcons.check,
                                  size: 16,
                                  color: palette.accent,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
