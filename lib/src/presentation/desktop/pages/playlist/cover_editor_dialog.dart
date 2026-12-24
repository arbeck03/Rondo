import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/playlist_cover/cover_icons.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_painter.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/playlist_cover_editor.dart'
    show artworkCoverPalette;

/// The cover maker: the phone's cover editor in the board's dialog.
Future<void> showCoverEditorDialog(
  BuildContext context,
  LibraryItem playlist,
) => showDeskDialog<void>(
  context,
  builder: (context) => CoverEditorDialog(playlist: playlist),
);

String coverShapeName(S s, CoverShape shape) => switch (shape) {
  CoverShape.orbs => s.shapeOrbs,
  CoverShape.arcs => s.shapeArcs,
  CoverShape.stripes => s.shapeStripes,
  CoverShape.blocks => s.shapeBlocks,
  CoverShape.rings => s.shapeRings,
  CoverShape.waves => s.shapeWaves,
  CoverShape.peaks => s.shapePeaks,
  CoverShape.dots => s.shapeDots,
  CoverShape.sunburst => s.shapeSunburst,
  CoverShape.zigzag => s.shapeZigzag,
};

String coverFontName(CoverFont font) => switch (font) {
  CoverFont.manrope => 'Manrope',
  CoverFont.inter => 'Inter',
  CoverFont.onest => 'Onest',
  CoverFont.montserrat => 'Montserrat',
};

/// "musicNotes" → "Music notes", the name of a cover icon.
String coverIconName(String key) {
  final words = key
      .replaceAllMapped(RegExp('[A-Z]'), (m) => ' ${m[0]!.toLowerCase()}')
      .trim();
  return words.isEmpty ? key : words[0].toUpperCase() + words.substring(1);
}

class CoverEditorDialog extends ConsumerStatefulWidget {
  const CoverEditorDialog({required this.playlist, super.key});

  final LibraryItem playlist;

  @override
  ConsumerState<CoverEditorDialog> createState() => _CoverEditorDialogState();
}

class _CoverEditorDialogState extends ConsumerState<CoverEditorDialog> {
  late PlaylistCoverDesign _design;
  late final TextEditingController _title;
  late final bool _hasCustom;
  CoverPalette? _artworkPalette;
  var _touched = false;
  var _busy = false;
  String? _error;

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
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _loadArtworkPalette() async {
    final palette = await artworkCoverPalette(ref, widget.playlist);
    if (!mounted || palette == null) return;
    setState(() {
      _artworkPalette = palette;
      if (!_hasCustom && !_touched) {
        _design = _design.copyWith(palette: palette);
      }
    });
  }

  void _update(PlaylistCoverDesign design) => setState(() {
    _touched = true;
    _design = design;
  });

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(playlistCoversProvider.notifier)
          .save(widget.playlist.id, _design);
      if (mounted) Navigator.of(context).pop();
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = S.of(context).couldNotSaveCover;
      });
    }
  }

  Future<void> _useOriginal() async {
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
    final palette = AppPalette.from(context);
    final palettes = [?_artworkPalette, ...coverPalettes];
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: Center(
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          label: s.coverFor(widget.playlist.name),
          explicitChildNodes: true,
          child: Container(
            width: 840,
            margin: const EdgeInsets.all(24),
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.coverFor(widget.playlist.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DeskText.dialogTitle.copyWith(
                            fontSize: 24,
                            letterSpacing: -0.72,
                            color: palette.text,
                          ),
                        ),
                      ),
                      DeskIconButton(
                        icon: DeskIcons.close,
                        label: s.close,
                        size: 36,
                        iconSize: 20,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 36,
                        children: [
                          SizedBox(
                            width: 340,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 16,
                              children: [
                                SizedBox.square(
                                  dimension: 340,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(22),
                                    child: RepaintBoundary(
                                      child: CustomPaint(
                                        painter: PlaylistCoverPainter(_design),
                                      ),
                                    ),
                                  ),
                                ),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    PillButton(
                                      label: s.surpriseMe,
                                      icon: DeskIcons.shuffle,
                                      height: 40,
                                      onPressed: () => _surprise(palettes),
                                    ),
                                    if (_hasCustom)
                                      PillButton(
                                        label: s.useTheFourCovers,
                                        height: 40,
                                        onPressed: _busy
                                            ? null
                                            : () => unawaited(_useOriginal()),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Expanded(child: _form(s, palettes)),
                        ],
                      ),
                    ),
                  ),
                  if (_error case final error?) ...[
                    const SizedBox(height: 12),
                    DeskErrorLine(error),
                  ],
                  const SizedBox(height: 26),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 10,
                    children: [
                      PillButton(
                        label: s.cancel,
                        height: 44,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      PillButton(
                        label: s.useThisCover,
                        height: 44,
                        style: PillStyle.primary,
                        onPressed: _busy ? null : () => unawaited(_save()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Another drawing, with another shape and other colours.
  void _surprise(List<CoverPalette> palettes) {
    final random = Random();
    _update(
      _design.copyWith(
        seed: random.nextInt(1 << 31),
        shape: CoverShape.values[random.nextInt(CoverShape.values.length)],
        palette: palettes[random.nextInt(palettes.length)],
      ),
    );
  }

  Widget _form(S s, List<CoverPalette> palettes) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      _Field(
        label: s.coverShape,
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final shape in CoverShape.values)
              _ShapeTile(
                design: _design.copyWith(
                  shape: shape,
                  placement: CoverTitlePlacement.none,
                  icon: () => null,
                ),
                label: coverShapeName(s, shape),
                selected: _design.shape == shape,
                onPressed: () => _update(_design.copyWith(shape: shape)),
              ),
          ],
        ),
      ),
      _Field(
        label: s.coverColours,
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (i, option) in palettes.indexed)
              _Swatch(
                palette: option,
                label: option == _artworkPalette
                    ? s.coverFromArtwork
                    : s.coverColourOption(
                        i + (_artworkPalette == null ? 1 : 0),
                      ),
                selected: _design.palette == option,
                onPressed: () => _update(_design.copyWith(palette: option)),
              ),
          ],
        ),
      ),
      _Field(
        label: s.coverTitle,
        child: _TitleField(
          controller: _title,
          onChanged: (value) => _update(_design.copyWith(title: value)),
        ),
      ),
      _Field(
        label: s.coverLetters,
        child: DeskChips<CoverFont>(
          options: {
            for (final font in CoverFont.values) font: coverFontName(font),
          },
          value: _design.font,
          onChanged: (font) => _update(_design.copyWith(font: font)),
        ),
      ),
      _Field(
        label: s.whereItSits,
        child: DeskChips<CoverTitlePlacement>(
          options: {
            CoverTitlePlacement.top: s.coverTop,
            CoverTitlePlacement.center: s.coverMiddle,
            CoverTitlePlacement.bottom: s.coverBottom,
            CoverTitlePlacement.none: s.noTitle,
          },
          value: _design.placement,
          onChanged: (placement) =>
              _update(_design.copyWith(placement: placement)),
        ),
      ),
      Wrap(
        spacing: 24,
        runSpacing: 14,
        children: [
          _Field(
            label: s.coverFontSize,
            child: SizedBox(
              height: 36,
              child: _SizeSlider(
                design: _design,
                onChanged: (scale) =>
                    _update(_design.copyWith(titleScale: scale)),
              ),
            ),
          ),
          _Field(
            label: s.coverIcon,
            child: _IconPicker(
              value: _design.icon,
              onChanged: (icon) => _update(_design.copyWith(icon: () => icon)),
            ),
          ),
        ],
      ),
    ],
  );
}

/// A part of the form: a small label over its control.
class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      Text(
        label,
        style: DeskText.caption.copyWith(color: AppPalette.from(context).muted),
      ),
      child,
    ],
  );
}

/// The cover drawn with one of the shapes, small.
class _ShapeTile extends StatelessWidget {
  const _ShapeTile({
    required this.design,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final PlaylistCoverDesign design;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      onPressed: onPressed,
      label: label,
      tooltip: label,
      selected: selected,
      radius: 16,
      builder: (context, hovered) => Container(
        width: 60,
        height: 60,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: palette.raised,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? palette.text
                : hovered
                ? palette.dim
                : palette.raised,
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: RepaintBoundary(
            child: CustomPaint(
              size: const Size.square(46),
              painter: PlaylistCoverPainter(design),
            ),
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.palette,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final CoverPalette palette;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final app = AppPalette.from(context);
    return DeskPressable(
      onPressed: onPressed,
      label: label,
      tooltip: label,
      selected: selected,
      radius: 21,
      builder: (context, hovered) => Container(
        width: 42,
        height: 42,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected
                ? app.text
                : hovered
                ? app.dim
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: DecoratedBox(
          // An outline, so near-black covers still show on the dialog.
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: app.raised),
          ),
          child: ClipOval(
            child: CustomPaint(painter: _SwatchPainter(palette)),
          ),
        ),
      ),
    );
  }
}

class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(this.palette);

  final CoverPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..drawRect(rect, Paint()..color = palette.background)
      // Split along the diagonal: the ground, and the first shape's colour.
      ..drawPath(
        Path()
          ..moveTo(size.width, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close(),
        Paint()..color = palette.shape(0),
      );
  }

  @override
  bool shouldRepaint(_SwatchPainter oldDelegate) =>
      oldDelegate.palette != palette;
}

class _TitleField extends StatelessWidget {
  const _TitleField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final style = DeskText.body.copyWith(color: palette.text);
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: palette.raised,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Semantics(
        label: S.of(context).coverTitle,
        textField: true,
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          maxLength: 60,
          style: style,
          cursorColor: palette.accent,
          decoration: const InputDecoration(
            isCollapsed: true,
            contentPadding: EdgeInsets.zero,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            counterText: '',
          ),
        ),
      ),
    );
  }
}

class _SizeSlider extends StatelessWidget {
  const _SizeSlider({required this.design, required this.onChanged});

  final PlaylistCoverDesign design;
  final ValueChanged<double> onChanged;

  static const double _span = coverTitleScaleMax - coverTitleScaleMin;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final scale = design.titleScale.clamp(
      coverTitleScaleMin,
      coverTitleScaleMax,
    );
    final percent = '${(scale * 100).round()}%';
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        SizedBox(
          width: 150,
          child: DeskSlider(
            value: (scale - coverTitleScaleMin) / _span,
            label: S.of(context).coverFontSize,
            semanticValue: (_) => percent,
            step: 0.1 / _span,
            color: palette.text,
            onChanged: design.showsTitle
                ? (fraction) => onChanged(
                    (((coverTitleScaleMin + fraction * _span) * 10).round() /
                            10)
                        .clamp(coverTitleScaleMin, coverTitleScaleMax),
                  )
                : null,
          ),
        ),
        Text(
          percent,
          style: DeskText.menu.copyWith(
            fontWeight: FontWeight.w700,
            color: palette.text,
          ),
        ),
      ],
    );
  }
}

/// The chosen icon, opening a grid of the phone's cover icons.
class _IconPicker extends StatelessWidget {
  const _IconPicker({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final icon = value == null ? null : coverIcons[value];
    final name = value == null ? s.coverNoIcon : coverIconName(value!);
    return Builder(
      builder: (anchor) => DeskPressable(
        label: '${s.coverIcon}: $name',
        radius: 17,
        onPressed: () => unawaited(
          showDeskPopover(
            anchor,
            label: s.coverIcon,
            endInset: -260,
            builder: (context) => _IconGrid(
              value: value,
              onChanged: (icon) {
                Navigator.of(context).pop();
                onChanged(icon);
              },
            ),
          ),
        ),
        builder: (context, hovered) => Container(
          height: 36,
          padding: const EdgeInsets.only(left: 14, right: 12),
          decoration: BoxDecoration(
            color: hovered ? hoverFill(palette) : palette.raised,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              if (icon != null) Icon(icon, size: 17, color: palette.text),
              Text(
                name,
                style: DeskText.button.copyWith(color: palette.text),
              ),
              DeskIcon(DeskIcons.chevronDown, size: 14, color: palette.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconGrid extends StatelessWidget {
  const _IconGrid({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    Widget option(String? key, Widget glyph, String label) {
      final selected = value == key;
      return DeskPressable(
        onPressed: () => onChanged(key),
        label: label,
        tooltip: label,
        selected: selected,
        radius: 8,
        builder: (context, hovered) => Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: selected
                ? palette.accent.withValues(alpha: 0.18)
                : hovered
                ? hoverFill(palette)
                : null,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? palette.accent : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Center(child: glyph),
        ),
      );
    }

    return Container(
      width: 340,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.elevated,
        borderRadius: BorderRadius.circular(DeskRadius.menu),
        border: Border.all(color: palette.divider),
        boxShadow: DeskShadow.floating(palette),
      ),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [
          option(
            null,
            DeskIcon(DeskIcons.close, size: 18, color: palette.muted),
            s.coverNoIcon,
          ),
          for (final MapEntry(:key, value: glyph) in coverIcons.entries)
            option(
              key,
              Icon(
                glyph,
                size: 20,
                color: value == key ? palette.accent : palette.text,
              ),
              coverIconName(key),
            ),
        ],
      ),
    );
  }
}
