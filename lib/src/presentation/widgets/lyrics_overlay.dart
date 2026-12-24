import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';
import 'package:jplayer/src/presentation/widgets/loading_icon.dart';

class LyricsLookupIndicator extends StatelessWidget {
  const LyricsLookupIndicator({required this.icon, super.key});

  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return LoadingIcon(
      icon: icon,
      spinner: SpinKitWave(
        size: (IconTheme.of(context).size ?? 24) * 0.5,
        itemCount: 4,
        color: Colors.red,
      ),
    );
  }
}

/// How the lines of [LyricsView] look: the phone's by default; the desktop
/// Now panel and Stage view pass their own sizes and fades.
class LyricsLook {
  const LyricsLook({
    this.size = 24,
    this.activeSize = 24,
    this.gap = 14,
    this.unsyncedGap = 20,
    this.height = 1.3,
    this.letterSpacing,
    this.dimColor,
    this.fade = phoneFade,
    this.scrollAlignment = 0.4,
    this.fontFamily,
    this.fontWeight = FontWeight.w800,
  });

  /// The system's font when null.
  final String? fontFamily;
  final FontWeight fontWeight;

  final double size;
  final double activeSize;

  /// Space between two lines, synced and not.
  final double gap;
  final double unsyncedGap;
  final double height;
  final double? letterSpacing;

  /// The colour of the other lines before [fade]; the palette's muted text
  /// when null.
  final Color? dimColor;

  /// The opacity of a line `distance` lines after the sung one (negative:
  /// before it; 0: no line is sung yet).
  final double Function(int distance) fade;

  /// Where the sung line sits in the view, 0 top to 1 bottom.
  final double scrollAlignment;

  /// Every line is laid out at this size, so nothing reflows when the sung
  /// line changes; the others are drawn scaled down to [size].
  double get layoutSize => size > activeSize ? size : activeSize;

  /// The scale of a line that is not sung.
  double get restScale => size / layoutSize;

  static double phoneFade(int distance) =>
      distance == 0 ? 0.4 : (0.45 - 0.03 * distance.abs()).clamp(0.25, 0.45);
}

class LyricsView extends ConsumerWidget {
  const LyricsView({
    this.padding = const EdgeInsets.symmetric(vertical: 24),
    this.color = Colors.white,
    this.look = const LyricsLook(),
    super.key,
  });

  final EdgeInsets padding;
  final Color color;
  final LyricsLook look;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    final song = ref.watch(barSongProvider);

    if (song == null) {
      return _Message(
        S.of(context).noLyrics,
        icon: RondoIcons.chat,
        color: color,
      );
    }

    return _LyricsBody(
      key: ValueKey(song.id),
      songId: song.id,
      device: device,
      padding: padding,
      color: color,
      look: look,
    );
  }
}

class LyricsOverlay extends ConsumerWidget {
  const LyricsOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isVisible = ref.watch(lyricsShownProvider);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: isVisible
          ? const _LyricsPanel(key: ValueKey(true))
          : const SizedBox.expand(key: ValueKey(false)),
    );
  }
}

class _LyricsPanel extends ConsumerWidget {
  const _LyricsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(barSongProvider);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: ColoredBox(
          color: Colors.black.withOpacity(0.45),
          child: SafeArea(
            child: Column(
              children: [
                _header(context, ref, song),
                const Expanded(
                  child: LyricsView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, WidgetRef ref, LibraryItem? song) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(32, 16, 12, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song?.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  if (song?.albumArtist != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      song!.albumArtist!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 15,
                        height: 1.2,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            HoverIconButton(
              onPressed: () =>
                  ref.read(lyricsVisibleProvider.notifier).state = false,
              color: Colors.white,
              iconSize: 24,
              tooltip: 'Close lyrics',
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      );
}

class _LyricsBody extends ConsumerStatefulWidget {
  const _LyricsBody({
    required this.songId,
    required this.device,
    required this.padding,
    required this.color,
    this.look = const LyricsLook(),
    super.key,
  });

  final String songId;
  final DeviceType device;
  final EdgeInsets padding;
  final Color color;
  final LyricsLook look;

  @override
  ConsumerState<_LyricsBody> createState() => _LyricsBodyState();
}

class _LyricsBodyState extends ConsumerState<_LyricsBody>
    with TickerProviderStateMixin {
  static const _maxExtrapolation = Duration(milliseconds: 1500);
  static const _userScrollCooldown = Duration(seconds: 5);

  /// How the view follows the sung line: critically damped, so it glides
  /// in without bouncing and keeps its speed when lines come quickly.
  static final _follow = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 110,
  );

  /// How long a tapped line waits for the player to report the new spot
  /// before taking whatever it says. A seek in a stream from a slow server
  /// takes seconds: taking the old spot sooner sent the view back to the
  /// line before the tap, then forward again.
  static const _seekPatience = Duration(seconds: 8);

  /// Positions this close to a tapped line's start belong to the seek.
  static const _seekWindow = Duration(milliseconds: 600);

  /// A tap seeks this far into the line, so a position rounded down by the
  /// player never shows the line before it.
  static const _seekLead = Duration(milliseconds: 40);

  final _clock = ValueNotifier<Duration>(Duration.zero);
  final _scrollController = ScrollController();
  final _sinceAnchor = Stopwatch();
  late final Ticker _ticker = createTicker(_onTick);
  late final AnimationController _scroller = AnimationController.unbounded(
    vsync: this,
  )..addListener(_onScrollFrame);

  /// The spot a tapped line asked for, until the player reports it.
  Duration? _pendingSeek;

  /// Where the song was when the line was tapped.
  Duration _tappedFrom = Duration.zero;
  final _sincePendingSeek = Stopwatch();
  Duration _anchor = Duration.zero;
  bool _playing = false;
  List<GlobalKey> _lineKeys = const [];
  int _activeLine = -1;

  /// The line sung before [_activeLine], and whether the change skipped
  /// lines (a tap, a seek): then only those two lines ease into their new
  /// look and the rest take it at once, so a long glide isn't spent
  /// re-blurring every line in between.
  int _previousLine = -1;
  bool _jumped = false;
  int _autoScrolls = 0;
  Timer? _resumeAutoScroll;
  bool _didInitialSync = false;
  double? _lastWidth;

  @override
  void initState() {
    super.initState();
    _clock.addListener(() => _syncActiveLine(_clock.value));
    ref
      ..listenManual(
        barProgressProvider.select((progress) => progress.position),
        (_, position) => _onPosition(position),
      )
      ..listenManual(barPlayingProvider, (_, playing) {
        _playing = playing;
        _updateTicker();
      }, fireImmediately: true)
      ..listenManual(
        lyricsProvider(widget.songId),
        (_, _) => _updateTicker(),
      );
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scroller.dispose();
    _clock.dispose();
    _scrollController.dispose();
    _resumeAutoScroll?.cancel();
    super.dispose();
  }

  void _anchorAt(Duration position) {
    _anchor = position;
    _sinceAnchor
      ..reset()
      ..start();
    _clock.value = position;
  }

  /// A position from the player. Right after a tap the player may still
  /// report where it was, or a hair before the tapped line: those are
  /// passed over so the line before never flashes.
  void _onPosition(Duration position) {
    if (_pendingSeek case final target?) {
      final waited = _sincePendingSeek.elapsed > _seekPatience;
      final near = (position - target).abs() <= _seekWindow;
      // Still the old spot (or nothing yet) while the seek is under way;
      // a third spot is a seek of its own, taken at once.
      final old = _tappedFrom + _sincePendingSeek.elapsed;
      final stale =
          position == Duration.zero ||
          (position - old).abs() <= const Duration(seconds: 3);
      if (!waited && !near && stale) return;
      if (!near && !stale) {
        _pendingSeek = null;
        _anchorAt(position);
        return;
      }
      if (!waited && position < target) {
        // Close, but still before the line: hold the line until it passes.
        if (_anchor != target) _anchorAt(target);
        return;
      }
      _pendingSeek = null;
    }
    _anchorAt(position);
  }

  void _seekToLine(LyricLine line, Duration offset) {
    final start = line.start;
    if (start == null) return;
    var target = start - offset + _seekLead;
    if (target < Duration.zero) target = Duration.zero;
    _pendingSeek = target;
    _tappedFrom = _clock.value;
    _sincePendingSeek
      ..reset()
      ..start();
    // A tap means "take me there": follow the line again at once.
    _resumeAutoScroll?.cancel();
    _resumeAutoScroll = null;
    _anchorAt(target);
    unawaited(ref.read(barControlsProvider).seek(target));
  }

  void _onTick(Duration _) {
    final elapsed = _sinceAnchor.elapsed;
    _clock.value =
        _anchor + (elapsed > _maxExtrapolation ? _maxExtrapolation : elapsed);
  }

  void _updateTicker() {
    final lyrics = ref.read(lyricsProvider(widget.songId)).valueOrNull;
    final shouldRun = _playing && (lyrics?.hasWordCues ?? false);
    if (shouldRun && !_ticker.isActive) {
      _anchorAt(_clock.value);
      _ticker.start();
    } else if (!shouldRun && _ticker.isActive) {
      _ticker.stop();
      _clock.value = _anchor;
    }
  }

  void _syncActiveLine(Duration position) {
    final lyrics = ref.read(lyricsProvider(widget.songId)).valueOrNull;
    if (lyrics == null || !lyrics.isSynced) return;

    final shifted = position + lyrics.offset;
    var index = -1;
    for (var i = 0; i < lyrics.lines.length; i++) {
      final start = lyrics.lines[i].start;
      if (start == null) continue;
      if (start > shifted) break;
      index = i;
    }

    if (index == _activeLine || !mounted) return;
    setState(() {
      _jumped = _activeLine >= 0 && (index - _activeLine).abs() > 1;
      _previousLine = _activeLine;
      _activeLine = index;
    });
    _scrollToActiveLine();
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification is UserScrollNotification &&
        notification.direction != ScrollDirection.idle) {
      _scroller.stop();
      _resumeAutoScroll?.cancel();
      _resumeAutoScroll = Timer(_userScrollCooldown, () {
        _resumeAutoScroll = null;
        if (mounted) _scrollToActiveLine();
      });
    }
    return _autoScrolls > 0;
  }

  void _scrollToActiveLine() {
    if (_resumeAutoScroll != null) return;
    if (_activeLine < 0 || _activeLine >= _lineKeys.length) return;
    if (!_scrollController.hasClients) return;
    final line = _lineKeys[_activeLine].currentContext?.findRenderObject();
    if (line == null || !line.attached) return;
    final viewport = RenderAbstractViewport.maybeOf(line);
    if (viewport == null) return;
    final position = _scrollController.position;
    final target = viewport
        .getOffsetToReveal(line, widget.look.scrollAlignment)
        .offset
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if ((target - position.pixels).abs() < 0.5 && !_scroller.isAnimating) {
      return;
    }
    // Starts from the current speed, so a line that comes mid-glide bends
    // the path instead of stopping and starting again.
    final velocity = _scroller.isAnimating ? _scroller.velocity : 0.0;
    _scroller.value = position.pixels;
    _scroller.animateWith(
      SpringSimulation(
        _follow,
        position.pixels,
        target,
        velocity,
        tolerance: const Tolerance(distance: 0.5, velocity: 5),
      ),
    );
  }

  void _onScrollFrame() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    _autoScrolls++;
    position.jumpTo(
      _scroller.value.clamp(position.minScrollExtent, position.maxScrollExtent),
    );
    _autoScrolls--;
  }

  TextAlign get _textAlign => switch (ref.watch(lyricsAlignmentProvider)) {
    LyricsAlignment.left => TextAlign.left,
    LyricsAlignment.center => TextAlign.center,
    LyricsAlignment.right => TextAlign.right,
  };

  @override
  Widget build(BuildContext context) {
    final lyrics = ref.watch(lyricsProvider(widget.songId));

    return lyrics.when(
      loading: () => _Message(
        S.of(context).lookingForLyrics,
        icon: RondoIcons.refresh,
        color: widget.color,
      ),
      error: (_, _) => _Message(
        S.of(context).couldNotLoadLyrics,
        icon: RondoIcons.warning,
        color: widget.color,
      ),
      data: (lyrics) {
        final lines = lyrics?.lines ?? const <LyricLine>[];
        if (lines.isEmpty) {
          return _Message(
            S.of(context).noLyrics,
            icon: RondoIcons.chat,
            color: widget.color,
          );
        }

        if (_lineKeys.length != lines.length) {
          _lineKeys = List.generate(lines.length, (_) => GlobalKey());
        }
        if (!_didInitialSync) {
          _didInitialSync = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _anchorAt(ref.read(barProgressProvider).position);
              _syncActiveLine(_clock.value);
            }
          });
        }

        final isSynced = lyrics!.isSynced;
        final textAlign = _textAlign;
        final blur = ref.watch(lyricsBlurProvider);
        final scale = ref.watch(lyricsTextSizeProvider) / 100;

        return LayoutBuilder(
          builder: (context, constraints) {
            // A resized panel rewraps the lines: bring the sung one back.
            if (constraints.maxWidth != _lastWidth) {
              final first = _lastWidth == null;
              _lastWidth = constraints.maxWidth;
              if (!first) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _scrollToActiveLine();
                });
              }
            }
            return _scrollView(
              lines,
              lyrics,
              isSynced: isSynced,
              textAlign: textAlign,
              blur: blur,
              scale: scale,
            );
          },
        );
      },
    );
  }

  Widget _scrollView(
    List<LyricLine> lines,
    Lyrics lyrics, {
    required bool isSynced,
    required TextAlign textAlign,
    required LyricsBlur blur,
    required double scale,
  }) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
    child: Scrollbar(
      controller: _scrollController,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: widget.padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < lines.length; i++)
                _line(
                  i,
                  lines[i],
                  isSynced: isSynced,
                  offset: lyrics.offset,
                  textAlign: textAlign,
                  blur: blur,
                  scale: scale,
                ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _line(
    int index,
    LyricLine line, {
    required bool isSynced,
    required Duration offset,
    required TextAlign textAlign,
    required LyricsBlur blur,
    required double scale,
  }) {
    final isActive = isSynced && index == _activeLine;
    final start = line.start;
    final trimmed = line.text.trim();
    final text = trimmed.isEmpty ? '♪' : trimmed;
    final look = widget.look;
    final signed = (isSynced && _activeLine >= 0 && !isActive)
        ? index - _activeLine
        : 0;
    final distance = signed.abs();
    final blurSigma = distance == 0 ? 0.0 : blur.sigmaFor(distance);
    final fade = look.fade(signed);
    final dim = look.dimColor ?? AppPalette.from(context).muted;
    final layoutSize = look.layoutSize;
    // The lines not sung are laid out as big as the sung one and drawn
    // smaller, so the rest of the lyrics never move when the sung line
    // grows; this takes the extra height back out of the gap.
    final slack = isSynced ? (layoutSize - look.size) * look.height / 2 : 0;
    final gap = (isSynced ? look.gap : look.unsyncedGap) / 2 - slack;
    final eased = !_jumped || isActive || index == _previousLine;
    Duration ease(int ms) => eased ? Duration(milliseconds: ms) : Duration.zero;
    final scaleAlignment = switch (textAlign) {
      TextAlign.right || TextAlign.end => Alignment.centerRight,
      TextAlign.center => Alignment.center,
      _ => Alignment.centerLeft,
    };

    return Padding(
      key: _lineKeys[index],
      padding: EdgeInsets.symmetric(
        vertical: (gap < 0 ? 0 : gap) * scale,
      ),
      child: MouseRegion(
        cursor: isSynced && start != null
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        child: GestureDetector(
          onTap: (isSynced && start != null)
              ? () => _seekToLine(line, offset)
              : null,
          behavior: HitTestBehavior.opaque,
          child: AnimatedScale(
            scale: (!isSynced || isActive) ? 1 : look.restScale,
            alignment: scaleAlignment,
            duration: ease(450),
            curve: Curves.easeOutCubic,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: blurSigma),
              duration: ease(350),
              curve: Curves.easeOutCubic,
              builder: (context, sigma, child) => sigma < 0.05
                  ? child!
                  : ImageFiltered(
                      imageFilter: ImageFilter.blur(
                        sigmaX: sigma,
                        sigmaY: sigma,
                      ),
                      child: child,
                    ),
              child: AnimatedDefaultTextStyle(
                duration: ease(350),
                curve: Curves.easeOutCubic,
                textAlign: textAlign,
                style: TextStyle(
                  color: (!isSynced || isActive)
                      ? widget.color
                      : dim.withValues(alpha: fade),
                  fontSize: (isSynced ? layoutSize : look.size) * scale,
                  fontFamily: look.fontFamily,
                  fontWeight: look.fontWeight,
                  height: look.height,
                  letterSpacing: look.letterSpacing,
                ),
                child: isActive
                    ? _ActiveLineText(
                        line: line,
                        text: text,
                        leading: line.text.length - line.text.trimLeft().length,
                        clock: _clock,
                        offset: offset,
                        textAlign: textAlign,
                      )
                    : Text(text, textAlign: textAlign),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A lyrics state (`ice-N-LyricsNone`): a 32 px muted icon over a 15/700
/// message.
class _Message extends StatelessWidget {
  const _Message(this.text, {required this.icon, required this.color});

  final String text;
  final RondoIcons icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Semantics(
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RondoIcon(icon, size: 32, color: AppPalette.from(context).muted),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ActiveLineText extends StatefulWidget {
  const _ActiveLineText({
    required this.line,
    required this.text,
    required this.leading,
    required this.clock,
    required this.offset,
    required this.textAlign,
  });

  final LyricLine line;
  final String text;
  final int leading;
  final ValueListenable<Duration> clock;
  final Duration offset;
  final TextAlign textAlign;

  @override
  State<_ActiveLineText> createState() => _ActiveLineTextState();
}

class _ActiveLineTextState extends State<_ActiveLineText> {
  final _base = TextPainter();
  final _sung = TextPainter();

  @override
  void dispose() {
    _base.dispose();
    _sung.dispose();
    super.dispose();
  }

  void _layout(TextStyle style, double maxWidth) {
    final color = style.color ?? Colors.white;
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    for (final (painter, paintColor) in [
      (_base, color.withValues(alpha: color.a * 0.45)),
      (_sung, color),
    ]) {
      painter
        ..text = TextSpan(
          text: widget.text,
          style: style.copyWith(color: paintColor),
        )
        ..textAlign = widget.textAlign
        ..textDirection = direction
        ..textScaler = scaler
        ..layout(maxWidth: maxWidth);
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    return LayoutBuilder(
      builder: (context, constraints) {
        _layout(style, constraints.maxWidth);
        return CustomPaint(
          painter: _ActiveLinePainter(
            base: _base,
            sung: _sung,
            line: widget.line,
            text: widget.text,
            leading: widget.leading,
            clock: widget.clock,
            offset: widget.offset,
            fontSize: style.fontSize ?? 14,
            textAlign: widget.textAlign,
          ),
          child: Text(
            widget.text,
            textAlign: widget.textAlign,
            style: const TextStyle(color: Colors.transparent),
          ),
        );
      },
    );
  }
}

class _ActiveLinePainter extends CustomPainter {
  _ActiveLinePainter({
    required this.base,
    required this.sung,
    required this.line,
    required this.text,
    required this.leading,
    required this.clock,
    required this.offset,
    required this.fontSize,
    required this.textAlign,
  }) : super(repaint: line.cues.isEmpty ? null : clock);

  final TextPainter base;
  final TextPainter sung;
  final LyricLine line;
  final String text;
  final int leading;
  final ValueListenable<Duration> clock;
  final Duration offset;
  final double fontSize;
  final TextAlign textAlign;

  double get _bleed => fontSize * 0.25;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(
      switch (textAlign) {
        TextAlign.right => size.width - base.width,
        TextAlign.center => (size.width - base.width) / 2,
        _ => 0,
      },
      0,
    );
    if (line.cues.isEmpty) {
      _paintSung(canvas, origin, null);
      return;
    }

    base.paint(canvas, origin);
    final clip = _sungClip();
    if (clip != null) _paintSung(canvas, origin, clip);
  }

  Path? _sungClip() {
    final progress = line.wordProgressAt(clock.value + offset);
    if (progress == null) return null;

    final wordStart = (progress.cue.position - leading).clamp(0, text.length);
    var wordEnd = (progress.cue.endPosition - leading).clamp(
      wordStart,
      text.length,
    );
    while (wordEnd > wordStart && text[wordEnd - 1].trim().isEmpty) {
      wordEnd--;
    }

    final clip = Path();
    for (final box in sung.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: wordStart),
    )) {
      clip.addRect(_bled(box.toRect()));
    }

    final wordBoxes = sung.getBoxesForSelection(
      TextSelection(baseOffset: wordStart, extentOffset: wordEnd),
    );
    var remaining =
        wordBoxes.fold<double>(0, (sum, box) => sum + box.right - box.left) *
        progress.fraction;
    for (final box in wordBoxes) {
      if (remaining <= 0) break;
      final width = remaining.clamp(0.0, box.right - box.left);
      remaining -= width;
      final left = box.direction == TextDirection.rtl
          ? box.right - width
          : box.left;
      clip.addRect(
        _bled(Rect.fromLTWH(left, box.top, width, box.bottom - box.top)),
      );
    }
    return clip;
  }

  void _paintSung(Canvas canvas, Offset origin, Path? clip) {
    canvas
      ..save()
      ..translate(origin.dx, origin.dy);
    if (clip != null) canvas.clipPath(clip);
    sung.paint(canvas, Offset.zero);
    canvas.restore();
  }

  Rect _bled(Rect rect) => Rect.fromLTRB(
    rect.left,
    rect.top - _bleed,
    rect.right,
    rect.bottom + _bleed,
  );

  @override
  bool shouldRepaint(_ActiveLinePainter old) => true;
}
