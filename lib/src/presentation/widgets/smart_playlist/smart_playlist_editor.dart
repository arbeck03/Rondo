import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/core/smart_playlists/smart_presets.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/download_badge_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/domain/providers/user_playlists_provider.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_playlists_notifier.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/utils/smart_playlist_actions.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';
import 'package:jplayer/src/presentation/widgets/playlist_editor.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_rule_rows.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_rule_sheets.dart';
import 'package:jplayer/src/presentation/widgets/song_row_view.dart';

/// Opens the page with the rules of [existing], or of a new playlist. The
/// saved playlist, or null when nothing was saved.
Future<SmartPlaylist?> showSmartPlaylistEditor(
  BuildContext context, {
  SmartPlaylist? existing,
  SmartRules? rules,
}) => Navigator.of(context, rootNavigator: true).push<SmartPlaylist>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => SmartPlaylistEditor(existing: existing, rules: rules),
  ),
);

/// The rules of a playlist that fills itself (board `SmartEdit`).
class SmartPlaylistEditor extends ConsumerStatefulWidget {
  const SmartPlaylistEditor({this.existing, this.rules, super.key});

  /// What a new playlist starts with, for instance from a search in words.
  final SmartRules? rules;

  final SmartPlaylist? existing;

  @override
  ConsumerState<SmartPlaylistEditor> createState() =>
      _SmartPlaylistEditorState();
}

class _SmartPlaylistEditorState extends ConsumerState<SmartPlaylistEditor> {
  static const _previewDelay = Duration(milliseconds: 700);
  static const _previewRows = 5;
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
      widget.rules ??
      SmartRules(
        root: RuleGroup(children: [SmartRule.initial(SmartField.genre)]),
        maxSongs: 100,
      );
  late SmartRefresh _refresh = widget.existing?.refresh ?? SmartRefresh.daily;
  late bool _wasSaved;
  late bool _saveNew;

  SmartResult? _preview;
  int? _scanned;
  Object? _previewError;
  var _previewRunning = false;
  var _previewAgain = false;
  Timer? _previewTimer;
  String? _error;
  var _busy = false;
  var _nodeKeys = <int>[];
  var _nextKey = 0;

  bool get _creating => widget.existing == null;

  bool get _hasRules => _rules.root.allRules.isNotEmpty;

  bool get _canSave =>
      !_busy && _name.text.trim().isNotEmpty && _hasRules && _rules.isValid;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _wasSaved =
        existing != null &&
        ref.read(downloadBadgeProvider((ItemKind.playlist, existing.id))) !=
            null;
    _saveNew = _wasSaved;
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

  void _setRoot(List<RuleNode> children, List<int> keys) {
    _nodeKeys = keys;
    _setRules(_rules.copyWith(root: _rules.root.copyWith(children: children)));
  }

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
    if (_name.text.trim().isEmpty ||
        smartPresets.any((p) => p.name == _name.text.trim())) {
      _name.text = preset.name;
    }
    _nodeKeys = [for (final _ in preset.rules.root.children) _nextKey++];
    _setRules(preset.rules);
  }

  RefSearch _searchFor(SmartField field) {
    final client = ref.read(mediaServerClientProvider);
    final libraryId = ref.read(currentLibraryProvider).valueOrNull?.id;
    bool matches(String name, String query) =>
        query.isEmpty || name.toLowerCase().contains(query.toLowerCase());
    List<RuleRef> refs(Iterable<LibraryItem> items) => [
      for (final item in items) RuleRef(id: item.id, name: item.name),
    ];

    return switch (field) {
      SmartField.genre => (query) async {
        final page = await client.getGenres(
          LibraryQuery(libraryId: libraryId, limit: 1000),
        );
        return refs(page.items.where((g) => matches(g.name, query)));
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
            (p) => p.id != widget.existing?.id && matches(p.name, query),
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

  Future<void> _save() async {
    if (!_canSave) return;
    final existing = widget.existing;
    if (existing != null &&
        _refresh == SmartRefresh.live &&
        existing.refresh != SmartRefresh.live &&
        !await confirmEveryTimeRefresh(context, ref, existing)) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final notifier = ref.read(smartPlaylistsProvider.notifier);
    try {
      final saved = existing == null
          ? await notifier.create(
              name: _name.text.trim(),
              rules: _rules,
              refresh: _refresh,
            )
          : await notifier.edit(
              existing.id,
              name: _name.text.trim(),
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
      unawaited(_applySaving(saved));
      if (mounted) Navigator.of(context).pop(saved);
    } on SmartPlaylistCycle {
      _fail(S.current.ruleCycle);
    } on InvalidSmartRules {
      _fail(S.current.rulesIncomplete);
    } on Object {
      _fail(S.current.couldNotSaveRules);
    }
  }

  /// Keeps the songs on this phone, or takes them off it again. New matches
  /// follow by themselves once the playlist is saved here.
  Future<void> _applySaving(SmartPlaylist playlist) async {
    if (!playlist.downloadable || _saveNew == _wasSaved) return;
    final downloads = ref.read(downloadManagerProvider);
    final refresher = ref.read(smartPlaylistRefresherProvider);
    try {
      if (!_saveNew) return await downloads.deletePlaylist(playlist.id);
      final songs = (await refresher.contents(playlist.id))?.songs;
      if (songs == null || songs.isEmpty) return;
      await downloads.downloadPlaylist(playlist.item, songs);
    } on Object catch (error) {
      debugPrint('[SmartPlaylists] saving the songs failed: $error');
    }
  }

  void _fail(String message) {
    if (mounted) {
      setState(() {
        _busy = false;
        _error = message;
      });
    }
  }

  bool get _ratings => ref.read(serverCapabilitiesProvider).ratings;

  List<SmartField> get _fields => [
    for (final field in SmartField.values)
      if (switch (field) {
        SmartField.rating => _ratings,
        SmartField.loudness =>
          ref.watch(libraryLoudnessKnownProvider) ||
              _rules.root.allRules.any((rule) => rule.field == field),
        _ => true,
      })
        field,
  ];

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                EditHeader(
                  onCancel: _busy ? null : () => Navigator.of(context).pop(),
                  doneLabel: s.save,
                  busy: _busy,
                  onDone: _canSave ? () => unawaited(_save()) : null,
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.only(
                      bottom: 40 + MediaQuery.paddingOf(context).bottom,
                    ),
                    children: [
                      if (_error case final error?)
                        NoticeBanner(
                          icon: RondoIcons.warning,
                          title: error,
                          isError: true,
                        ),
                      _nameField(s, p),
                      if (_creating) _presets(s, p),
                      ..._ruleSection(s),
                      ..._shapeSection(s),
                      const SizedBox(height: 6),
                      _previewSection(s, p),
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

  Widget _nameField(S s, AppPalette p) {
    final style = RondoText.screenTitle.copyWith(color: p.text);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
      child: TextField(
        controller: _name,
        onChanged: (_) => setState(() {}),
        style: style,
        maxLines: null,
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        cursorColor: p.accent,
        decoration: InputDecoration(
          isCollapsed: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 6),
          hintText: s.nameLabel,
          hintStyle: style.copyWith(color: p.placeholder),
        ),
      ),
    );
  }

  Widget _presets(S s, AppPalette p) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(
            s.startFrom,
            style: RondoText.body.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: p.muted,
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            spacing: 8,
            children: [
              for (final preset in smartPresets)
                if (!preset.needsRatings || _ratings)
                  RondoChip(
                    label: preset.name,
                    onTap: () => _applyPreset(preset),
                  ),
            ],
          ),
        ),
      ],
    ),
  );

  List<Widget> _ruleSection(S s) {
    final children = _rules.root.children;
    if (_nodeKeys.length != children.length) {
      _nodeKeys = [for (final _ in children) _nextKey++];
    }
    void add(RuleNode node) =>
        _setRoot([...children, node], [..._nodeKeys, _nextKey++]);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        child: SmartMatchLine(
          match: _rules.root.match,
          onChanged: (match) => _setRules(
            _rules.copyWith(root: _rules.root.copyWith(match: match)),
          ),
        ),
      ),
      for (final (index, node) in children.indexed)
        _node(index, node, children),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            SecondaryButton(
              label: s.rule,
              icon: RondoIcons.plus,
              height: 44,
              onPressed: () => unawaited(() async {
                final field = await showRuleFieldSheet(context, _fields);
                if (field != null) add(SmartRule.initial(field));
              }()),
            ),
            SecondaryButton(
              label: s.groupOfRules,
              icon: RondoIcons.plus,
              height: 44,
              onPressed: () => unawaited(() async {
                final field = await showRuleFieldSheet(context, _fields);
                if (field == null) return;
                add(
                  RuleGroup(
                    match: _rules.root.match == RuleMatch.all
                        ? RuleMatch.any
                        : RuleMatch.all,
                    children: [SmartRule.initial(field)],
                  ),
                );
              }()),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _node(int index, RuleNode node, List<RuleNode> children) {
    final key = _nodeKeys[index];
    void change(RuleNode next) =>
        _setRoot([...children]..[index] = next, _nodeKeys);
    void remove() => _setRoot(
      [...children]..removeAt(index),
      [..._nodeKeys]..removeAt(index),
    );
    return switch (node) {
      SmartRule() => SmartRuleRow(
        key: ValueKey('rule-$key'),
        rule: node,
        fields: _fields,
        searchFor: _searchFor,
        onChanged: change,
        onRemove: remove,
      ),
      RuleGroup() => SmartGroupBox(
        key: ValueKey('group-$key'),
        group: node,
        fields: _fields,
        searchFor: _searchFor,
        onChanged: change,
        onRemove: remove,
      ),
    };
  }

  /// Every order with both of its directions, as one list.
  List<SmartSort> get _sorts => [
    SmartSort.random,
    for (final field in SmartSortField.values)
      if (field != SmartSortField.random &&
          (field != SmartSortField.rating || _ratings))
        for (final descending in _byName(field) ? [false, true] : [true, false])
          SmartSort(
            field,
            descending: descending,
            window: field == _rules.sort.field ? _rules.sort.window : null,
          ),
  ];

  static bool _byName(SmartSortField field) =>
      field == SmartSortField.title ||
      field == SmartSortField.artist ||
      field == SmartSortField.album;

  Future<void> _pickOrder(S s) async {
    final sorts = _sorts;
    final now = sorts.indexWhere(
      (sort) =>
          sort.field == _rules.sort.field &&
          (sort.field == SmartSortField.random ||
              sort.descending == _rules.sort.descending),
    );
    final chosen = await showPickerSheet<int>(
      context,
      title: s.order,
      options: [
        for (final (index, sort) in sorts.indexed)
          PickerOption(index, smartSortLabel(s, sort)),
      ],
      selected: now,
    );
    if (chosen != null) _setRules(_rules.copyWith(sort: sorts[chosen]));
  }

  String _limitLabel(S s) => switch (_rules) {
    SmartRules(maxSongs: final max?) => s.songCount(max),
    SmartRules(maxMinutes: final max?) => s.minutesOnly(max),
    _ => s.noLimit,
  };

  Future<void> _pickLimit(S s) async {
    final chosen = await showSmartLimitSheet(
      context,
      songs: _rules.maxSongs,
      minutes: _rules.maxMinutes,
    );
    if (chosen == null) return;
    _setRules(
      _rules.copyWith(
        maxSongs: () => chosen.songs,
        maxMinutes: () => chosen.minutes,
      ),
    );
  }

  Future<void> _pickPerArtist(S s) async {
    final chosen = await showPickerSheet<int>(
      context,
      title: s.songsPerArtist,
      options: [
        PickerOption(0, s.noLimit),
        for (final max in {1, 2, 3, 5, 10, ?_rules.maxPerArtist})
          PickerOption(max, s.songCount(max)),
      ],
      selected: _rules.maxPerArtist ?? 0,
    );
    if (chosen == null) return;
    _setRules(
      _rules.copyWith(maxPerArtist: () => chosen == 0 ? null : chosen),
    );
  }

  Future<void> _pickRefresh(S s) async {
    final chosen = await showPickerSheet<SmartRefresh>(
      context,
      title: s.howOftenChanges,
      options: [
        for (final refresh in SmartRefresh.values)
          PickerOption(refresh, smartRefreshLabel(s, refresh)),
      ],
      selected: _refresh,
    );
    if (chosen != null) setState(() => _refresh = chosen);
  }

  List<Widget> _shapeSection(S s) => [
    SettingsTile(
      title: s.order,
      value: smartSortLabel(s, _rules.sort),
      onTap: () => unawaited(_pickOrder(s)),
    ),
    SettingsTile(
      title: s.atMost,
      value: _limitLabel(s),
      onTap: () => unawaited(_pickLimit(s)),
    ),
    SettingsTile(
      title: s.songsPerArtist,
      value: switch (_rules.maxPerArtist) {
        null => s.noLimit,
        final max => s.songCount(max),
      },
      onTap: () => unawaited(_pickPerArtist(s)),
    ),
    SettingsTile(
      title: s.changesLabel,
      value: smartRefreshLabel(s, _refresh),
      onTap: () => unawaited(_pickRefresh(s)),
    ),
    if (_refresh != SmartRefresh.live)
      SettingsSwitch(
        title: s.saveNewMatches,
        value: _saveNew,
        onChanged: (on) => setState(() => _saveNew = on),
      ),
  ];

  Widget _previewSection(S s, AppPalette p) {
    final note = RondoText.body.copyWith(color: p.muted, height: 1.4);
    final preview = _preview;
    final scanned = _scanned;
    final String title;
    if (!_hasRules) {
      title = s.addRuleFirst;
    } else if (!_rules.isValid) {
      title = s.finishRules;
    } else if (!_previewRunning && _previewError != null) {
      title = s.couldNotCheckLibrary;
    } else if (preview != null && !_previewRunning) {
      title = preview.truncated
          ? s.atLeastMatchNow(preview.matched)
          : s.matchNow(preview.matched);
    } else {
      title = scanned == null ? s.checking : s.checkedSongs(scanned);
    }
    final shown = _hasRules && _rules.isValid && !_previewRunning
        ? preview
        : null;
    final length = shown == null
        ? null
        : lengthLabel(
            s,
            shown.songs.fold(Duration.zero, (sum, song) => sum + song.duration),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(
          height: 1,
          thickness: 1,
          indent: 20,
          endIndent: 20,
          color: p.divider,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    title,
                    style: RondoText.itemTitle.copyWith(
                      fontSize: 17,
                      color: p.text,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (_previewRunning)
                WaitingRing(size: 20, color: p.text)
              else if (length != null)
                Text(length, style: note),
            ],
          ),
        ),
        if (shown != null && shown.songs.length < shown.matched)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: Text(s.keptOf(shown.songs.length), style: note),
          ),
        if (shown != null && shown.truncated)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: Text(s.rulesTruncated, style: note),
          ),
        if (shown != null)
          for (final song in shown.songs.take(_previewRows))
            SongRowView(
              song: song,
              isPlaying: false,
              showCover: true,
              edgePadding: 20,
            ),
      ],
    );
  }
}
