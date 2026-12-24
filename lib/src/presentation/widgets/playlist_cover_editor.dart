import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/app_font.dart';
import 'package:jplayer/src/core/playlist_cover/cover_icons.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_painter.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/providers/diagnostics_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Opens the page that makes a cover for [playlist]. [songs] saves asking the
/// server for them.
Future<void> showPlaylistCoverEditor(
  BuildContext context,
  LibraryItem playlist, {
  List<LibraryItem>? songs,
}) => Navigator.of(context, rootNavigator: true).push<void>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => PlaylistCoverEditor(playlist: playlist, songs: songs),
  ),
);

/// Board `CoverEdit`: the cover on top, then what is on it, its words and
/// its colours.
class PlaylistCoverEditor extends ConsumerStatefulWidget {
  const PlaylistCoverEditor({required this.playlist, this.songs, super.key});

  final LibraryItem playlist;
  final List<LibraryItem>? songs;

  @override
  ConsumerState<PlaylistCoverEditor> createState() =>
      _PlaylistCoverEditorState();
}

enum _Part { picture, words, colour }

class _PlaylistCoverEditorState extends ConsumerState<PlaylistCoverEditor> {
  late PlaylistCoverDesign _design;
  late final TextEditingController _title;
  late final bool _hasCustom;
  CoverPalette? _artworkPalette;
  bool _touched = false;
  bool _busy = false;
  bool _failed = false;
  var _part = _Part.picture;

  /// One song per album, for the covers to choose from.
  List<LibraryItem> _albums = const [];

  /// The decoded covers of `_design.pictures`.
  List<ui.Image> _pictures = const [];
  var _generation = 0;

  @override
  void initState() {
    super.initState();
    final existing = ref
        .read(playlistCoversProvider.notifier)
        .designOf(widget.playlist.id);
    _hasCustom = existing != null;
    _design =
        existing ??
        PlaylistCoverDesign.initial(
          widget.playlist.name,
          seed: widget.playlist.id.hashCode,
        );
    _title = TextEditingController(text: _design.title);
    unawaited(_loadArtworkPalette());
    unawaited(_loadAlbums());
  }

  @override
  void dispose() {
    _title.dispose();
    for (final picture in _pictures) {
      picture.dispose();
    }
    super.dispose();
  }

  Future<void> _loadAlbums() async {
    final List<LibraryItem> songs;
    try {
      songs =
          widget.songs ??
          await ref
              .read(playlistSongsSourceProvider)
              .songsOf(widget.playlist.id);
    } on Object {
      return;
    }
    if (!mounted) return;
    final seen = <String>{};
    setState(() {
      _albums = [
        for (final song in songs)
          if (song.images.hasCover && seen.add(_pictureId(song))) song,
      ];
    });
    if (_design.pictures.isNotEmpty) await _usePictures(_design.pictures);
  }

  static String _pictureId(LibraryItem song) => song.albumId ?? song.id;

  /// Decodes the covers and puts them on the cover, all or none.
  Future<void> _usePictures(List<String> ids) async {
    final generation = ++_generation;
    final decoded = <ui.Image>[];
    for (final id in ids) {
      final song = _albums.where((song) => _pictureId(song) == id).firstOrNull;
      final image = song == null
          ? null
          : await _decode(ref.read(imageServiceProvider).itemImage(song));
      if (image != null) decoded.add(image);
      if (!mounted) break;
    }
    if (!mounted || generation != _generation || decoded.length < ids.length) {
      for (final image in decoded) {
        image.dispose();
      }
      return;
    }
    final before = _pictures;
    setState(() => _pictures = decoded);
    for (final picture in before) {
      picture.dispose();
    }
  }

  Future<ui.Image?> _decode(ImageProvider provider) {
    final done = Completer<ui.Image?>();
    final stream = provider.resolve(createLocalImageConfiguration(context));
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        if (!done.isCompleted) done.complete(info.image.clone());
        info.dispose();
        stream.removeListener(listener);
      },
      onError: (_, _) {
        if (!done.isCompleted) done.complete(null);
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
    return done.future;
  }

  void _choosePictures(List<String> ids) {
    _update(_design.copyWith(pictures: ids));
    unawaited(_usePictures(ids));
  }

  Future<void> _loadArtworkPalette() async {
    if (!widget.playlist.images.hasCover) return;
    try {
      final uri = ref
          .read(mediaServerClientProvider)
          .imageUri(widget.playlist, size: 256);
      final generator = await PaletteGenerator.fromImageProvider(
        ref.read(imageServiceProvider).artworkImage(uri, size: 256),
        size: const Size(128, 128),
        maximumColorCount: 12,
      );
      final palette = _paletteFrom(generator);
      if (!mounted || palette == null) return;
      setState(() {
        _artworkPalette = palette;
        if (!_hasCustom && !_touched) {
          _design = _design.copyWith(palette: palette);
        }
      });
    } on Object {
      return;
    }
  }

  static CoverPalette? _paletteFrom(PaletteGenerator generator) {
    final background =
        generator.darkMutedColor?.color ??
        generator.darkVibrantColor?.color ??
        generator.dominantColor?.color;
    if (background == null) return null;
    final shapes = <Color>[];
    for (final color in [
      generator.vibrantColor?.color,
      generator.lightVibrantColor?.color,
      generator.mutedColor?.color,
      generator.lightMutedColor?.color,
      generator.dominantColor?.color,
      ...generator.colors,
    ].nonNulls) {
      if (color == background || shapes.contains(color)) continue;
      shapes.add(color);
      if (shapes.length == 3) break;
    }
    if (shapes.isEmpty) return null;
    return CoverPalette(
      background: background,
      shapes: shapes,
      text: background.computeLuminance() > 0.45
          ? const Color(0xFF151515)
          : Colors.white,
    );
  }

  void _update(PlaylistCoverDesign design) => setState(() {
    _touched = true;
    _design = design;
  });

  bool get _picturesReady =>
      _design.pictures.isEmpty || _pictures.length == _design.pictures.length;

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final png = _design.pictures.isEmpty
          ? null
          : await renderPlaylistCover(_design, pictures: _pictures);
      await ref
          .read(playlistCoversProvider.notifier)
          .save(widget.playlist.id, _design, png: png);
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error, stackTrace) {
      unawaited(
        ref
            .read(diagnosticsProvider)
            .capture(
              error,
              operation: 'playlist-cover.save',
              stackTrace: stackTrace,
            ),
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  Future<void> _reset() async {
    setState(() => _busy = true);
    await ref
        .read(playlistCoversProvider.notifier)
        .remove(widget.playlist.id)
        .catchError((Object _) {});
    if (mounted) Navigator.of(context).pop();
  }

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
                BackHeader(
                  title: s.coverTitle,
                  actions: [
                    if (_busy)
                      SizedBox.square(
                        dimension: 48,
                        child: Center(
                          child: WaitingRing(size: 20, color: p.text),
                        ),
                      )
                    else
                      RondoIconButton(
                        icon: RondoIcons.check,
                        label: s.saveCover,
                        onPressed: _picturesReady
                            ? () => unawaited(_save())
                            : null,
                      ),
                  ],
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.only(
                      bottom: 30 + MediaQuery.paddingOf(context).bottom,
                    ),
                    children: [
                      if (_failed)
                        NoticeBanner(
                          icon: RondoIcons.warning,
                          title: s.couldNotSaveCover,
                          isError: true,
                        ),
                      _preview(context),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                        child: Row(
                          spacing: 8,
                          children: [
                            for (final part in _Part.values)
                              Expanded(
                                child: RondoChip(
                                  label: switch (part) {
                                    _Part.picture => s.pictureTab,
                                    _Part.words => s.wordsTab,
                                    _Part.colour => s.colourTab,
                                  },
                                  selected: part == _part,
                                  expand: true,
                                  onTap: () => setState(() => _part = part),
                                ),
                              ),
                          ],
                        ),
                      ),
                      ...switch (_part) {
                        _Part.picture => _picturePart(s, p),
                        _Part.words => _wordsPart(s, p),
                        _Part.colour => _colourPart(s),
                      },
                      if (_hasCustom) ...[
                        const SizedBox(height: 14),
                        SheetRow(
                          icon: RondoIcons.refresh,
                          label: s.useOriginal,
                          onTap: _busy ? null : () => unawaited(_reset()),
                        ),
                      ],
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

  Widget _preview(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
    child: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: max(200, MediaQuery.sizeOf(context).height * 0.46),
        ),
        child: AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: RepaintBoundary(
              child: CustomPaint(
                painter: PlaylistCoverPainter(
                  _design,
                  pictures: _design.pictures.isEmpty ? const [] : _pictures,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _heading(String text) => SectionHeader(text);

  List<Widget> _picturePart(S s, AppPalette p) {
    final images = ref.watch(imageServiceProvider);
    final four = [for (final song in _albums.take(4)) _pictureId(song)];
    final drawn = _design.pictures.isEmpty;
    return [
      if (_albums.isNotEmpty) ...[
        _heading(s.fromSongsHere),
        _Strip(
          height: 92,
          gap: 12,
          children: [
            for (final song in _albums.take(40))
              _Choice(
                size: 84,
                label: s.useCoverOf(song.albumName ?? song.name),
                selected:
                    _design.pictures.length == 1 &&
                    _design.pictures.single == _pictureId(song),
                onTap: () => _choosePictures([_pictureId(song)]),
                child: CoverArt(
                  size: 84,
                  radius: 14,
                  image: images.itemImage(song),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (four.length == 4)
          SheetRow(
            icon: RondoIcons.grid,
            label: s.fourCovers,
            color: _design.pictures.length == 4 ? p.accent : null,
            onTap: () => _choosePictures(four),
          ),
      ],
      _heading(s.drawnPicture),
      _Strip(
        height: 92,
        gap: 12,
        children: [
          for (final (index, shape) in CoverShape.values.indexed)
            _Choice(
              size: 84,
              label: s.shapeNumber(index + 1),
              selected: drawn && _design.shape == shape,
              onTap: () =>
                  _update(_design.copyWith(shape: shape, pictures: const [])),
              child: _drawing(_design.copyWith(shape: shape)),
            ),
        ],
      ),
      if (drawn) ...[
        const SizedBox(height: 14),
        SheetRow(
          icon: RondoIcons.shuffle,
          label: s.shuffleShapes,
          onTap: () =>
              _update(_design.copyWith(seed: Random().nextInt(1 << 31))),
        ),
      ],
      _heading(s.iconOnIt),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Wrap(
          children: [
            _icon(null, RondoIcon(RondoIcons.close, color: p.text), s.noIcon),
            for (final entry in coverIcons.entries)
              _icon(
                entry.key,
                Icon(entry.value, size: 24, color: p.text),
                entry.key,
              ),
          ],
        ),
      ),
    ];
  }

  Widget _drawing(PlaylistCoverDesign design) => ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: CustomPaint(
      size: const Size.square(84),
      painter: PlaylistCoverPainter(design, decorations: false),
    ),
  );

  Widget _icon(String? key, Widget icon, String label) => _Choice(
    size: 48,
    radius: 12,
    label: label,
    selected: _design.icon == key,
    onTap: () => _update(_design.copyWith(icon: () => key)),
    child: Center(child: icon),
  );

  List<Widget> _wordsPart(S s, AppPalette p) {
    final scale = _design.titleScale.clamp(
      coverTitleScaleMin,
      coverTitleScaleMax,
    );
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
        child: RondoTextField(
          label: s.wordsOnIt,
          controller: _title,
          inputFormatters: [LengthLimitingTextInputFormatter(60)],
          onChanged: (value) => _update(_design.copyWith(title: value)),
        ),
      ),
      _heading(s.wordsWhere),
      SegmentedTabs<CoverTitlePlacement>(
        values: CoverTitlePlacement.values,
        selected: _design.placement,
        labelOf: (placement) => switch (placement) {
          CoverTitlePlacement.none => s.wordsHidden,
          CoverTitlePlacement.top => s.wordsTop,
          CoverTitlePlacement.center => s.wordsCentre,
          CoverTitlePlacement.bottom => s.wordsBottom,
        },
        onSelected: (placement) =>
            _update(_design.copyWith(placement: placement)),
      ),
      _heading(s.wordsSize),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Slider(
          value: scale,
          min: coverTitleScaleMin,
          max: coverTitleScaleMax,
          divisions: ((coverTitleScaleMax - coverTitleScaleMin) * 10).round(),
          semanticFormatterCallback: (value) =>
              '${s.wordsSize} ${(value * 100).round()}%',
          onChanged: _design.showsTitle
              ? (value) => _update(
                  _design.copyWith(
                    titleScale: ((value * 10).round() / 10).clamp(
                      coverTitleScaleMin,
                      coverTitleScaleMax,
                    ),
                  ),
                )
              : null,
        ),
      ),
      _heading(s.wordsFont),
      SegmentedTabs<AppFont>(
        values: AppFont.values,
        selected: _design.font,
        labelOf: (font) => switch (font) {
          AppFont.manrope => 'Manrope',
          AppFont.inter => 'Inter',
          AppFont.onest => 'Onest',
        },
        onSelected: (font) => _update(_design.copyWith(font: font)),
      ),
    ];
  }

  List<Widget> _colourPart(S s) {
    final palettes = [?_artworkPalette, ...coverPalettes];
    return [
      _heading(s.coloursOnIt),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (index, palette) in palettes.indexed)
              _Choice(
                size: 84,
                label: s.colourNumber(index + 1),
                selected: _design.palette == palette,
                onTap: () => _update(_design.copyWith(palette: palette)),
                child: _drawing(_design.copyWith(palette: palette)),
              ),
          ],
        ),
      ),
    ];
  }
}

/// Something to choose, with a ring around the chosen one.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.size,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
    this.radius = 14,
  });

  final double size;
  final double radius;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    onTap: onTap,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        margin: const EdgeInsets.all(4),
        foregroundDecoration: selected
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(radius + 3),
                border: Border.all(
                  color: AppPalette.from(context).text,
                  width: 3,
                  strokeAlign: BorderSide.strokeAlignOutside,
                ),
              )
            : null,
        child: child,
      ),
    ),
  );
}

class _Strip extends StatefulWidget {
  const _Strip({required this.children, this.height = 56, this.gap = 8});

  final List<Widget> children;
  final double height;
  final double gap;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_controller.hasClients) return;
    final position = _controller.position;
    if (position.maxScrollExtent <= 0) return;
    final delta = event.scrollDelta.dx.abs() > event.scrollDelta.dy.abs()
        ? event.scrollDelta.dx
        : event.scrollDelta.dy;
    final target = (position.pixels + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (target == position.pixels) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => position.jumpTo(target),
    );
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerSignal: _onPointerSignal,
    child: ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      child: SizedBox(
        height: widget.height,
        child: ListView.separated(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: widget.children.length,
          separatorBuilder: (_, _) => SizedBox(width: widget.gap),
          itemBuilder: (_, index) => Center(child: widget.children[index]),
        ),
      ),
    ),
  );
}
