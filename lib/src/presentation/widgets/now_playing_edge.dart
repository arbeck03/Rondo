import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:just_audio_background/just_audio_background.dart';

/// The styles of the song's text on the player (`NowEdge`).
abstract final class EdgeText {
  static const title = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 1.12,
    letterSpacing: -1.44,
  );

  /// For a title that doesn't fit in two lines of [title].
  static const smallTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.12,
    letterSpacing: -1.12,
  );
  static final TextStyle artist = RondoText.body.copyWith(
    fontSize: 15,
    height: 1.4,
  );
  static final TextStyle album = RondoText.caption.copyWith(height: 1.45);

  static const gap = 7.0;

  static double line(TextStyle style, TextScaler text) =>
      text.scale(style.fontSize! * style.height!).ceilToDouble();

  /// Under the title: the artists and the album.
  static double below(TextScaler text) =>
      gap + line(artist, text) + line(album, text);

  /// The style and number of lines for [title]: two large ones, two smaller
  /// ones when it doesn't fit, one when there isn't [height] for two.
  static (TextStyle, int) fit(
    String title, {
    required double width,
    required double height,
    required TextScaler text,
    required TextStyle base,
  }) {
    for (final (style, lines) in [(EdgeText.title, 2), (smallTitle, 2)]) {
      final painter = TextPainter(
        text: TextSpan(text: title, style: base.merge(style)),
        textDirection: TextDirection.ltr,
        textScaler: text,
        maxLines: lines,
        ellipsis: '…',
      )..layout(maxWidth: width);
      final fits =
          painter.height <= height &&
          (style == smallTitle ||
              !painter.didExceedMaxLines &&
                  // A word is never broken while it fits in the smaller size.
                  painter.minIntrinsicWidth <= width);
      painter.dispose();
      if (fits) return (style, lines);
    }
    return (smallTitle, 1);
  }
}

/// Where the cover ends and whether the next song has room, in the space of
/// [height] above the seek line (`NowEdge`).
@immutable
class EdgeLayout {
  const EdgeLayout._({
    required this.cover,
    required this.showsNext,
    required this.textHeight,
  });

  factory EdgeLayout.of({
    required double width,
    required double height,
    required double screenHeight,
    required double headerBottom,
    required TextScaler text,
  }) {
    // The title counts as one line: a second one goes up over the fade.
    final withoutNext =
        height -
        bottomGap -
        EdgeText.below(text) -
        EdgeText.line(EdgeText.title, text) -
        coverGap;
    final next = nextGap + nextHeight(text);
    final showsNext = withoutNext - next >= screenHeight * 0.4;
    return EdgeLayout._(
      cover: (showsNext ? withoutNext - next : withoutNext).clamp(
        0,
        width * maxRatio,
      ),
      showsNext: showsNext,
      textHeight: math.max(
        0,
        height - bottomGap - (showsNext ? next : 0) - headerBottom,
      ),
    );
  }

  /// The cover's height against its width, at most.
  static const maxRatio = 1.2;

  /// Between the cover and a title of one line.
  static const coverGap = 12.0;

  /// Between the song's text and the next song.
  static const nextGap = 10.0;

  /// Above the seek line, whose touch area takes [PlayerDeck.reach] of the 26.
  static const bottomGap = 26.0 - 10;

  static double nextHeight(TextScaler text) =>
      math.max(48, text.scale(13) * 1.35 + 12);

  final double cover;
  final bool showsNext;

  /// The most the title, artists and album can take, below the header.
  final double textHeight;
}

/// The cover over the whole width, from the top of the screen: shaded for
/// the status bar and the buttons, and fading into the page below.
class EdgeCover extends ConsumerStatefulWidget {
  const EdgeCover({required this.song, required this.next, super.key});

  final MediaItem? song;

  /// Loaded ahead, so it is there when its song starts.
  final MediaItem? next;

  @override
  ConsumerState<EdgeCover> createState() => _EdgeCoverState();
}

class _EdgeCoverState extends ConsumerState<EdgeCover> {
  /// How long the old cover may wait for the new one.
  static const _patience = Duration(milliseconds: 800);

  late Uri? _shown = widget.song?.artUri;
  Uri? _ahead;
  Timer? _wait;
  double _dragged = 0;

  /// The size to ask the server for: the cover fills its height, too.
  int _pixels = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pixels =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context) *
                EdgeLayout.maxRatio)
            .ceil();
    _loadAhead();
  }

  @override
  void didUpdateWidget(EdgeCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    final cover = widget.song?.artUri;
    if (cover != oldWidget.song?.artUri) unawaited(_change(cover));
    _loadAhead();
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  void _loadAhead() {
    final cover = widget.next?.artUri;
    if (cover == null || cover == _ahead) return;
    _ahead = cover;
    final images = ref.read(imageServiceProvider);
    for (final image in {
      images.artworkImage(cover),
      images.artworkImage(cover, size: _pixels),
    }) {
      unawaited(precacheImage(image, context, onError: (_, _) {}));
    }
  }

  /// The old cover stays until the new one can be drawn.
  Future<void> _change(Uri? cover) async {
    _wait?.cancel();
    void show() {
      _wait?.cancel();
      if (mounted && widget.song?.artUri == cover && _shown != cover) {
        setState(() => _shown = cover);
      }
    }

    _wait = Timer(_patience, show);
    await precacheImage(
      ref.read(imageServiceProvider).artworkImage(cover),
      context,
      onError: (_, _) {},
    );
    show();
  }

  /// A swipe to the side goes to the song before or after.
  void _onDragEnd(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    final far = _dragged.abs() > context.size!.width / 4;
    if (!far && speed.abs() < 300) return;
    final forward = (speed.abs() >= 300 ? speed : _dragged) < 0;
    final index = (ref.read(barQueueIndexProvider) ?? 0) + (forward ? 1 : -1);
    if (index < 0 || index >= ref.read(barQueueProvider).length) return;
    final platform = Theme.of(context).platform;
    if (platform == TargetPlatform.iOS || platform == TargetPlatform.android) {
      unawaited(HapticFeedback.selectionClick());
    }
    unawaited(ref.read(barControlsProvider).skipTo(index, autoPlay: false));
  }

  @override
  Widget build(BuildContext context) {
    final page = AppPalette.from(context).background;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onHorizontalDragStart: (_) => _dragged = 0,
      onHorizontalDragUpdate: (details) => _dragged += details.primaryDelta!,
      onHorizontalDragEnd: _onDragEnd,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = math.max(1, constraints.maxHeight);
          double at(double dp) => (dp / height).clamp(0, 1);
          return Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 300),
                  // The old one stays whole under the new one, so the page
                  // doesn't shine through halfway.
                  switchOutCurve: const Threshold(0),
                  layoutBuilder: (current, previous) => Stack(
                    fit: StackFit.expand,
                    children: [...previous, ?current],
                  ),
                  child: _Picture(
                    key: ValueKey(_shown),
                    cover: _shown,
                    pixels: _pixels,
                  ),
                ),
              ),
              DecoratedBox(
                key: const ValueKey('cover-fade'),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      page.withValues(alpha: 0),
                      page.withValues(alpha: 0.75),
                      page,
                    ],
                    stops: const [0.66, 0.9, 1],
                  ),
                ),
              ),
              // Black under white icons, whatever the palette.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: const [
                      Color(0x9E000000),
                      Color(0x47000000),
                      Color(0x00000000),
                    ],
                    stops: [0, at(70), at(130)],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// One cover: the small one that is on the phone, and over it the sharp one
/// once it is in.
class _Picture extends ConsumerWidget {
  const _Picture({required this.cover, required this.pixels, super.key});

  final Uri? cover;
  final int pixels;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final small = images.artworkImage(cover);
    final sharp = images.artworkImage(cover, size: pixels);
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: p.raised),
        Image(
          image: small,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => ColoredBox(
            color: p.raised,
            child: Center(
              child: RondoIcon(RondoIcons.disc, size: 64, color: p.muted),
            ),
          ),
        ),
        if (sharp != small)
          Image(
            image: sharp,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
      ],
    );
  }
}

/// "Next: Undertow", which opens the queue.
class NextSongRow extends ConsumerWidget {
  const NextSongRow({required this.next, required this.onTap, super.key});

  final MediaItem next;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    // The words around the title, wherever a language has them.
    const mark = '\u0000';
    final around = s.nextSongIs(mark).split(mark);
    return Semantics(
      button: true,
      label: s.nextSongIs(next.title),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Row(
          spacing: 10,
          children: [
            CoverArt(
              size: 28,
              radius: 6,
              image: ref.watch(imageServiceProvider).artworkImage(next.artUri),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: around.first,
                  children: [
                    TextSpan(
                      text: next.title,
                      style: TextStyle(
                        color: p.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    for (final rest in around.skip(1)) TextSpan(text: rest),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RondoText.caption.copyWith(color: p.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
