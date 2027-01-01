import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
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
import 'package:jplayer/src/presentation/widgets/loading_icon.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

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

class LyricsView extends ConsumerWidget {
  const LyricsView({
    this.padding = const EdgeInsets.symmetric(vertical: 24),
    this.stage = false,
    super.key,
  });

  final EdgeInsets padding;

  /// Three large lines instead of the whole text: just heard, now, next
  /// (`LandLyrics`). Lyrics without times still show as a text to scroll.
  final bool stage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(barSongProvider);
    if (song == null) return const SizedBox.shrink();
    return _LyricsBody(
      key: ValueKey(song.id),
      songId: song.id,
      padding: padding,
      stage: stage,
    );
  }
}

class _LyricsBody extends ConsumerStatefulWidget {
  const _LyricsBody({
    required this.songId,
    required this.padding,
    required this.stage,
    super.key,
  });

  final String songId;
  final EdgeInsets padding;
  final bool stage;

  @override
  ConsumerState<_LyricsBody> createState() => _LyricsBodyState();
}

class _LyricsBodyState extends ConsumerState<_LyricsBody>
    with SingleTickerProviderStateMixin {
  static const _maxExtrapolation = Duration(milliseconds: 1500);
  static const _userScrollCooldown = Duration(seconds: 5);

  /// Every line has this size, the one being sung too: a line that grows
  /// wraps differently, and its words jump to the next row.
  static const _lineSize = 28.0;

  final _clock = ValueNotifier<Duration>(Duration.zero);
  final _scrollController = ScrollController();
  final _sinceAnchor = Stopwatch();
  late final Ticker _ticker = createTicker(_onTick);
  Duration _anchor = Duration.zero;
  bool _playing = false;
  List<GlobalKey> _lineKeys = const [];
  int _activeLine = -1;
  int _autoScrolls = 0;
  Timer? _resumeAutoScroll;
  bool _didInitialSync = false;

  @override
  void initState() {
    super.initState();
    _clock.addListener(() => _syncActiveLine(_clock.value));
    ref
      ..listenManual(
        barProgressProvider.select((progress) => progress.position),
        (_, position) => _anchorAt(position),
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
    setState(() => _activeLine = index);
    _scrollToActiveLine();
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification is UserScrollNotification &&
        notification.direction != ScrollDirection.idle) {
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
    final lineContext = _lineKeys[_activeLine].currentContext;
    if (lineContext == null) return;
    _autoScrolls++;
    unawaited(
      Scrollable.ensureVisible(
        lineContext,
        alignment: 0.4,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      ).whenComplete(() => _autoScrolls--),
    );
  }

  void _lookAgain() => ref.invalidate(lyricsProvider(widget.songId));

  /// Just heard, now and next. The middle line keeps one size and one place
  /// for the whole song: the largest at which its longest line fits.
  Widget _stage(List<LyricLine> lines, Lyrics lyrics, double scale) {
    final p = AppPalette.from(context);
    String at(int index) {
      if (index < 0 || index >= lines.length) return '';
      final text = lines[index].text.trim();
      return text.isEmpty ? '♪' : text;
    }

    final now = _activeLine < 0 ? '♪' : at(_activeLine);
    Widget aside(String text, Color color) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: _textAlign,
      style: TextStyle(
        fontSize: 26 * scale,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.78 * scale,
        height: 1.25,
        color: color,
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaler = MediaQuery.textScalerOf(context);
        TextStyle style(double size) => TextStyle(
          fontFamily: DefaultTextStyle.of(context).style.fontFamily,
          fontSize: size,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.04 * size,
          height: 1.1,
          color: p.text,
        );
        // Two single lines and the gaps around the middle one.
        final room =
            constraints.maxHeight - 2 * scaler.scale(26 * scale) * 1.25 - 36;
        final (size, height) = _stageFit(
          [for (var i = 0; i < lines.length; i++) at(i)],
          style,
          scaler: scaler,
          largest: 50.0 * scale,
          width: constraints.maxWidth,
          room: room,
        );
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [
            aside(at(_activeLine - 1), p.chevron),
            Flexible(
              child: Semantics(
                liveRegion: true,
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  child: Container(
                    key: ValueKey(_activeLine),
                    width: double.infinity,
                    height: height,
                    alignment: Alignment.center,
                    child: Text(now, textAlign: _textAlign, style: style(size)),
                  ),
                ),
              ),
            ),
            aside(at(_activeLine + 1), p.muted),
          ],
        );
      },
    );
  }

  (Object, (double, double))? _fit;

  /// The size for the middle line, and the height of the tallest one at it.
  (double, double) _stageFit(
    List<String> texts,
    TextStyle Function(double size) style, {
    required TextScaler scaler,
    required double largest,
    required double width,
    required double room,
  }) {
    final key = (
      texts.length,
      scaler,
      largest,
      width,
      room,
      style(largest).fontFamily,
    );
    if (_fit case (final known, final fit) when known == key) return fit;
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    );
    double heightOf(String text, double size) {
      painter
        ..text = TextSpan(text: text, style: style(size))
        ..layout(maxWidth: width);
      return painter.height;
    }

    var size = largest;
    for (final text in texts) {
      while (size > 18 && heightOf(text, size) > room) {
        size -= 2;
      }
    }
    var height = 0.0;
    for (final text in texts) {
      height = max(height, heightOf(text, size));
    }
    painter.dispose();
    final fit = (size, height);
    _fit = (key, fit);
    return fit;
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
      loading: () => const LyricsLoading(),
      error: (_, _) => LyricsFailed(onRetry: _lookAgain),
      data: (lyrics) {
        final lines = lyrics?.lines ?? const <LyricLine>[];
        if (lines.isEmpty) {
          return lyrics?.instrumental ?? false
              ? const LyricsInstrumental()
              : LyricsMissing(onRetry: _lookAgain);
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
        if (widget.stage && isSynced) return _stage(lines, lyrics, scale);

        return ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: ShaderMask(
              shaderCallback: (rect) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black, Colors.black, Colors.transparent],
                stops: [0, 0.86, 1],
              ).createShader(rect),
              blendMode: BlendMode.dstIn,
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
      },
    );
  }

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
    final distance = (isSynced && _activeLine >= 0 && !isActive)
        ? (index - _activeLine).abs()
        : 0;
    final blurSigma = distance == 0 ? 0.0 : blur.sigmaFor(distance);
    final p = AppPalette.from(context);
    // Heard lines step back; the ones to come stay readable.
    final color = !isSynced || isActive
        ? p.text
        : index < _activeLine
        ? p.chevron
        : p.muted;
    final size = _lineSize * scale;
    final still = MediaQuery.disableAnimationsOf(context);

    final textWidget = AnimatedDefaultTextStyle(
      duration: still ? Duration.zero : const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      textAlign: textAlign,
      style: TextStyle(
        fontFamily: DefaultTextStyle.of(context).style.fontFamily,
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.025 * size,
        height: 1.25,
      ),
      child: isActive
          ? RepaintBoundary(
              child: _ActiveLineText(
                line: line,
                text: text,
                leading: line.text.length - line.text.trimLeft().length,
                clock: _clock,
                offset: offset,
                textAlign: textAlign,
              ),
            )
          : Text(text, textAlign: textAlign),
    );

    return RepaintBoundary(
      key: _lineKeys[index],
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 11 * scale),
        child: MouseRegion(
          cursor: isSynced && start != null
              ? SystemMouseCursors.click
              : MouseCursor.defer,
          child: GestureDetector(
            onTap: (isSynced && start != null)
                ? () => ref.read(barControlsProvider).seek(start)
                : null,
            behavior: HitTestBehavior.opaque,
            child: blur == LyricsBlur.off
                ? textWidget
                : TweenAnimationBuilder<double>(
                    tween: Tween(end: blurSigma),
                    duration: still
                        ? Duration.zero
                        : const Duration(milliseconds: 500),
                    curve: Curves.easeInOutCubic,
                    builder: (context, sigma, child) => sigma < 0.05
                        ? child!
                        : ImageFiltered(
                            imageFilter: ImageFilter.blur(
                              sigmaX: sigma,
                              sigmaY: sigma,
                            ),
                            child: child,
                          ),
                    child: textWidget,
                  ),
          ),
        ),
      ),
    );
  }
}

/// Lyrics are being looked for.
class LyricsLoading extends ConsumerWidget {
  const LyricsLoading({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return LyricsState(
      mark: const WaitingRing(size: 30),
      title: s.lookingForLyrics,
      message: ref.watch(settingProvider(AppSetting.lrclibLyrics))
          ? s.lyricsLookupBoth
          : s.lyricsLookupServer,
    );
  }
}

/// Nobody has lyrics for this song.
class LyricsMissing extends ConsumerWidget {
  const LyricsMissing({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return LyricsState(
      icon: RondoIcons.lyrics,
      title: s.noLyrics,
      message: ref.watch(isOfflineProvider)
          ? s.noLyricsOffline
          : ref.watch(settingProvider(AppSetting.lrclibLyrics))
          ? s.noLyricsBoth
          : s.noLyricsServer,
      actionLabel: s.searchAgain,
      onAction: onRetry,
    );
  }
}

/// A source marks the song as having no words.
class LyricsInstrumental extends StatelessWidget {
  const LyricsInstrumental({super.key});

  @override
  Widget build(BuildContext context) => LyricsState(
    icon: RondoIcons.disc,
    title: S.of(context).instrumental,
    message: S.of(context).instrumentalHint,
  );
}

/// The lookup failed.
class LyricsFailed extends StatelessWidget {
  const LyricsFailed({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => LyricsState(
    icon: RondoIcons.warning,
    title: S.of(context).couldNotLoadLyrics,
    message: S.of(context).lyricsErrorHint,
    actionLabel: S.of(context).tryAgain,
    onAction: onRetry,
  );
}

/// One of the four states without lyrics (`LyricsNone`): a mark at the left,
/// a line saying what is going on, why, and what can be done.
class LyricsState extends StatelessWidget {
  const LyricsState({
    required this.title,
    required this.message,
    this.icon,
    this.mark,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final RondoIcons? icon;
  final Widget? mark;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final glyph = icon;
    final label = actionLabel;
    return Align(
      alignment: Alignment.topLeft,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 22),
        child: Semantics(
          liveRegion: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (glyph != null)
                RondoIcon(glyph, size: 28, color: p.muted)
              else
                ?mark,
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: RondoText.itemTitle.copyWith(color: p.text),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: RondoText.caption.copyWith(
                        fontSize: 14,
                        height: 1.5,
                        color: p.muted,
                      ),
                    ),
                    if (label != null) ...[
                      const SizedBox(height: 14),
                      SecondaryButton(label: label, onPressed: onAction),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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
