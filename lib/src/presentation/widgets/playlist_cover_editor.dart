import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/app_font.dart';
import 'package:jplayer/src/core/playlist_cover/built_in_cover.dart';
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
import 'package:jplayer/src/presentation/widgets/cover_mosaic.dart';

/// Lets the user pick a photo and reads it; null when they pick none. It is
/// the system's own picker, which needs no permission.
final coverPhotoPickerProvider = Provider<Future<Uint8List?> Function()>(
  (_) => () async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'images',
          mimeTypes: ['image/*'],
          extensions: ['jpg', 'jpeg', 'png', 'webp', 'heic', 'heif'],
          uniformTypeIdentifiers: ['public.image'],
        ),
      ],
    );
    return file?.readAsBytes();
  },
);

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

enum _Part { original, picture, words, colour }

class _PlaylistCoverEditorState extends ConsumerState<PlaylistCoverEditor> {
  late PlaylistCoverDesign _design;
  late final TextEditingController _title;
  late final bool _hasCustom;
  CoverPalette? _artworkPalette;
  bool _touched = false;
  bool _busy = false;
  bool _failed = false;
  late var _part = _hasCustom ? _Part.picture : _Part.original;

  /// One song per album, for the covers to choose from.
  List<LibraryItem> _albums = const [];

  /// The background of `_design` when it has one: decoded, and as it is kept.
  ui.Image? _picture;
  Uint8List? _background;

  /// A photo that turned out not to be a picture.
  bool _badPhoto = false;
  var _generation = 0;

  @override
  void initState() {
    super.initState();
    final existing = ref
        .read(playlistCoversProvider.notifier)
        .designOf(widget.playlist.id);
    _hasCustom = existing != null;
    final builtIn = BuiltInCover.of(widget.playlist.id);
    _design =
        existing ??
        (builtIn != null
            ? PlaylistCoverDesign.from(builtIn, widget.playlist.name)
            : PlaylistCoverDesign.initial(
                widget.playlist.name,
                seed: EphemeralPlaylistId.coverKey(widget.playlist.id).hashCode,
              ));
    if (builtIn != null) {
      _artworkPalette = PlaylistCoverDesign.from(builtIn, '').palette;
    }
    _title = TextEditingController(text: _design.title);
    unawaited(_loadArtworkPalette());
    unawaited(_loadPictures());
  }

  @override
  void dispose() {
    _title.dispose();
    _picture?.dispose();
    super.dispose();
  }

  /// The background kept with the cover, and the covers to choose from.
  Future<void> _loadPictures() async {
    final kept = await ref
        .read(playlistCoversProvider.notifier)
        .backgroundOf(widget.playlist.id);
    if (!mounted) return;
    if (kept != null) await _useBackground(() async => kept);
    await _loadAlbums();
    if (!mounted || !_design.hasPicture || _picture != null) return;
    // Made before backgrounds were kept.
    final design = _design;
    if (design.pictures.isNotEmpty) await _usePictures(design.pictures);
    if (mounted && _picture == null && identical(design, _design)) {
      setState(
        () => _design = design.copyWith(pictures: const [], photo: false),
      );
    }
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
  }

  static String _pictureId(LibraryItem song) => song.albumId ?? song.id;

  /// Puts what [load] gives behind the cover; false when it is no picture,
  /// or another one was chosen meanwhile.
  Future<bool> _useBackground(Future<Uint8List?> Function() load) async {
    final generation = ++_generation;
    Uint8List? bytes;
    ui.Image? image;
    try {
      bytes = await load();
      if (bytes != null) image = await decodeCoverPicture(bytes);
    } on Object {
      image = null;
    }
    if (!mounted || generation != _generation || image == null) {
      image?.dispose();
      return false;
    }
    final before = _picture;
    setState(() {
      _picture = image;
      _background = bytes;
    });
    before?.dispose();
    return true;
  }

  /// Puts the covers of these albums behind the cover, all or none.
  Future<bool> _usePictures(List<String> ids) => _useBackground(() async {
    final decoded = <ui.Image>[];
    try {
      for (final id in ids) {
        final song = _albums
            .where((song) => _pictureId(song) == id)
            .firstOrNull;
        if (song == null || !mounted) return null;
        final image = await _decode(
          ref.read(imageServiceProvider).itemImage(song),
        );
        if (image == null) return null;
        decoded.add(image);
      }
      return await renderCoverBackground(decoded);
    } finally {
      for (final image in decoded) {
        image.dispose();
      }
    }
  });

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

  Future<void> _choosePictures(List<String> ids) async {
    setState(() => _badPhoto = false);
    if (await _usePictures(ids)) {
      _update(_design.copyWith(pictures: ids, photo: false));
    }
  }

  Future<void> _choosePhoto() async {
    setState(() => _badPhoto = false);
    final Uint8List? bytes;
    try {
      bytes = await ref.read(coverPhotoPickerProvider)();
    } on Object {
      if (mounted) setState(() => _badPhoto = true);
      return;
    }
    if (!mounted || bytes == null) return;
    // Kept the size of a cover, not as large as the camera made it.
    final used = await _useBackground(() async {
      final photo = await decodeCoverPicture(bytes!);
      try {
        return await renderCoverBackground([photo]);
      } finally {
        photo.dispose();
      }
    });
    if (!mounted) return;
    if (!used) return setState(() => _badPhoto = true);
    _update(_design.copyWith(pictures: const [], photo: true));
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

  bool get _pictureReady => !_design.hasPicture || _background != null;

  Future<void> _save() async {
    final covers = ref.read(playlistCoversProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final s = S.of(context);
    final id = widget.playlist.id;
    final name = widget.playlist.name;
    final original = _part == _Part.original;
    if (original && !_hasCustom) return Navigator.of(context).pop();
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final before = await covers.snapshot(id);
      if (original) {
        await covers.remove(id);
      } else {
        await covers.save(id, _design, background: _background);
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(original ? s.coverIsDefault(name) : s.coverKept(name)),
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: s.coverUndo,
            onPressed: () => unawaited(
              covers.putBack(id, before).catchError((Object _) {
                messenger.showSnackBar(
                  SnackBar(content: Text(s.couldNotSaveCover)),
                );
              }),
            ),
          ),
        ),
      );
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
                  title: s.coverFor(widget.playlist.name),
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
                        onPressed: _part == _Part.original || _pictureReady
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
                                    _Part.original => s.defaultTab,
                                    _Part.picture => s.pictureTab,
                                    _Part.words => s.wordsTab,
                                    _Part.colour => s.colourTab,
                                  },
                                  selected: part == _part,
                                  expand: true,
                                  padding: 8,
                                  onTap: () => setState(() => _part = part),
                                ),
                              ),
                          ],
                        ),
                      ),
                      ...switch (_part) {
                        _Part.original => _originalPart(s, p),
                        _Part.picture => _picturePart(s, p),
                        _Part.words => _wordsPart(s, p),
                        _Part.colour => _colourPart(s),
                      },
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
          // Smaller beside choices, so that they show without scrolling.
          maxWidth: max(
            200,
            MediaQuery.sizeOf(context).height *
                (_part == _Part.original ? 0.46 : 0.385),
          ),
        ),
        child: AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: RepaintBoundary(
              child: _part == _Part.original
                  ? _original()
                  : CustomPaint(
                      painter: PlaylistCoverPainter(
                        _design,
                        pictures: [if (_design.hasPicture) ?_picture],
                      ),
                    ),
            ),
          ),
        ),
      ),
    ),
  );

  /// What the playlist shows without a cover of the user's.
  Widget _original() {
    final images = ref.watch(imageServiceProvider);
    final cover = images.defaultCover(widget.playlist);
    return CoverMosaic(
      borderRadius: 0,
      images: cover != null
          ? [cover]
          : [for (final song in _albums.take(4)) images.itemImage(song)],
    );
  }

  List<Widget> _originalPart(S s, AppPalette p) => [
    Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Text(
        BuiltInCover.of(widget.playlist.id) != null
            ? s.defaultCoverDrawn(widget.playlist.name)
            : s.defaultCoverOther(widget.playlist.name),
        style: RondoText.body.copyWith(
          fontSize: 15,
          height: 1.5,
          color: p.muted,
        ),
      ),
    ),
  ];

  Widget _heading(String text) => SectionHeader(text);

  List<Widget> _picturePart(S s, AppPalette p) {
    final images = ref.watch(imageServiceProvider);
    final four = [for (final song in _albums.take(4)) _pictureId(song)];
    final drawn = !_design.hasPicture;
    return [
      if (_albums.isNotEmpty) ...[
        _heading(
          EphemeralPlaylistId.isGenerated(widget.playlist.id) ||
                  EphemeralPlaylistId.isInstantMix(widget.playlist.id)
              ? s.fromSongsInMix
              : s.fromSongsHere,
        ),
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
                onTap: () => unawaited(_choosePictures([_pictureId(song)])),
                child: CoverArt(
                  size: 84,
                  radius: 14,
                  image: images.itemImage(song),
                ),
              ),
          ],
        ),
      ],
      _heading(s.signOnIt),
      _Strip(
        height: 64,
        gap: 6,
        children: [
          _icon(null, RondoIcon(RondoIcons.close, color: p.text), s.noSign),
          for (final MapEntry(:key, :value) in coverSigns.entries)
            _icon(
              key,
              CustomPaint(
                size: const Size.square(30),
                painter: _SignPainter(value, p.text),
              ),
              key.replaceFirst('sign', ''),
            ),
          for (final entry in coverIcons.entries)
            _icon(
              entry.key,
              Icon(entry.value, size: 26, color: p.text),
              entry.key,
            ),
        ],
      ),
      const SizedBox(height: 10),
      if (_albums.isNotEmpty) ...[
        if (four.length == 4)
          SheetRow(
            icon: RondoIcons.grid,
            label: s.fourCovers,
            color: _design.pictures.length == 4 ? p.accent : null,
            onTap: () => unawaited(_choosePictures(four)),
          ),
      ],
      SheetRow(
        icon: RondoIcons.image,
        label: s.useAPhoto,
        subtitle: _badPhoto ? s.photoUnreadable : null,
        color: _design.photo ? p.accent : null,
        onTap: () => unawaited(_choosePhoto()),
      ),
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
              onTap: () => _update(
                _design.copyWith(
                  shape: shape,
                  pictures: const [],
                  photo: false,
                ),
              ),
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
    size: 56,
    label: label,
    selected: _design.icon == key,
    onTap: () => _update(_design.copyWith(icon: () => key)),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.from(context).surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(child: icon),
    ),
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

/// The sign of one of Rondo's own covers, by itself.
class _SignPainter extends CustomPainter {
  const _SignPainter(this.cover, this.color);

  final BuiltInCover cover;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..scale(size.width / 86)
    ..translate(-57, -57)
    ..drawPath(
      BuiltInCoverPainter.outlineOf(cover.path),
      Paint()..color = color,
    );

  @override
  bool shouldRepaint(_SignPainter oldDelegate) =>
      oldDelegate.cover != cover || oldDelegate.color != color;
}

/// Something to choose, with a ring around the chosen one.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.size,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final double size;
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
                borderRadius: BorderRadius.circular(17),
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
