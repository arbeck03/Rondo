import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Abstract artwork for a genre, drawn from its name: servers have no genre
/// images. The name is sorted into a [GenreFamily] (rock, hip-hop, jazz…),
/// and each family has its own motif and colours, so rock and rap never look
/// alike. The name's hash then varies positions and shifts the hue a little,
/// so "Rock" and "Hard Rock" are related but not identical. Names that match
/// no family get one of four neutral motifs on the design's genre tiles.
class GenreArt extends StatelessWidget {
  const GenreArt({required this.name, super.key});

  final String name;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _GenreArtPainter(GenreArtStyle.of(name)),
      child: const SizedBox.expand(),
    ),
  );
}

/// The kinds of genre that get their own picture.
enum GenreFamily {
  metal,
  hipHop,
  punk,
  electronic,
  ambient,
  classical,
  jazz,
  blues,
  soul,
  reggae,
  latin,
  country,
  folk,
  indie,
  rock,
  pop,
  other;

  /// Word starts that put a name in a family, tried in this order, so
  /// "Indie Rock" is indie, "Folk Rock" folk and "Synthpop" electronic.
  static const _keywords = <GenreFamily, List<String>>{
    metal: [
      'metal', 'deathcore', 'grindcore', 'djent', 'doom', 'sludge', //
      'thrash', 'black metal', 'heavy',
    ],
    hipHop: [
      'hip hop', 'hiphop', 'rap', 'trap', 'grime', 'drill', 'boom bap', //
      'crunk', 'gangsta', 'phonk',
    ],
    punk: [
      'punk', 'hardcore', 'emo', 'screamo', 'noise', 'industrial', //
      'riot grrrl', 'post hardcore',
    ],
    electronic: [
      'electro', 'techno', 'house', 'trance', 'edm', 'dubstep', 'dnb', //
      'drum and bass', 'drum n bass', 'd and b', 'jungle', 'breakbeat',
      'idm', 'synth', 'hardstyle', 'garage house', 'uk garage', 'bass music',
      'eurodance', 'big beat', 'footwork', 'club',
    ],
    ambient: [
      'ambient', 'new age', 'chill', 'downtempo', 'lo fi', 'lofi', 'drone', //
      'meditat', 'sleep', 'relax', 'trip hop',
    ],
    classical: [
      'classical', 'baroque', 'opera', 'orchestr', 'symphon', 'chamber', //
      'choral',
      'soundtrack',
      'score',
      'film',
      'romantic',
      'contemporary classical',
      'minimalism', 'piano', 'neoclassical',
    ],
    jazz: ['jazz', 'swing', 'bebop', 'bop', 'big band', 'fusion', 'lounge'],
    blues: ['blues', 'delta'],
    soul: [
      'soul', 'r and b', 'rnb', 'randb', 'funk', 'gospel', 'motown', //
      'neo soul', 'quiet storm',
    ],
    reggae: [
      'reggae', 'ska', 'dub', 'dancehall', 'rocksteady', 'afro', //
    ],
    latin: [
      'latin', 'salsa', 'reggaeton', 'cumbia', 'bachata', 'samba', 'tango', //
      'flamenco', 'merengue', 'bossa', 'mpb', 'mariachi', 'corrido',
    ],
    country: ['country', 'western', 'honky', 'outlaw', 'bluegrass'],
    folk: [
      'folk', 'acoustic', 'singer songwriter', 'celtic', 'americana', //
      'world', 'traditional', 'chanson', 'bard',
    ],
    indie: [
      'indie', 'alternative', 'alt ', 'shoegaze', 'dream pop', 'post rock', //
      'math rock', 'slowcore', 'bedroom', 'experimental', 'art rock',
    ],
    rock: [
      'rock', 'grunge', 'garage', 'psychedel', 'prog', 'surf', 'britpop', //
      'stoner',
    ],
    pop: [
      'pop', 'dance', 'disco', 'schlager', 'idol', 'boy band', 'girl group', //
      'eurovision',
    ],
  };

  /// The family of a genre name, by the first keyword that starts a word.
  static GenreFamily of(String name) {
    final words = ' ${_normalise(name)} ';
    for (final MapEntry(key: family, value: keywords) in _keywords.entries) {
      for (final keyword in keywords) {
        if (words.contains(' $keyword')) return family;
      }
    }
    return other;
  }

  /// Lower case, `&` as "and", anything else that isn't a letter or digit
  /// as a single space: "R&B" → "r and b", "Hip-Hop" → "hip hop".
  static String _normalise(String name) => name
      .toLowerCase()
      .replaceAll('&', ' and ')
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
      .trim();
}

/// The colours and motif chosen for one genre name.
@immutable
class GenreArtStyle {
  const GenreArtStyle._(
    this.family,
    this.ground,
    this.tone,
    this.accent,
    this.motif,
    this.seed,
  );

  factory GenreArtStyle.of(String name) {
    final seed = _fnv1a(name.trim().toLowerCase());
    final family = GenreFamily.of(name);
    final palette = _palettes[family];
    if (palette == null) {
      final ground = _grounds[seed % _grounds.length];
      final hsl = HSLColor.fromColor(ground);
      final tone = hsl
          .withSaturation(math.min(1, hsl.saturation + 0.25))
          .withLightness(0.62)
          .toColor();
      return GenreArtStyle._(
        family,
        ground,
        tone,
        tone,
        GenreFamily.other.index + (seed ~/ 7) % 4,
        seed,
      );
    }
    // A shift of up to ±14° keeps the family's colours recognisable while
    // genres of one family still differ.
    final shift = (seed % 29) - 14.0;
    return GenreArtStyle._(
      family,
      _shift(palette.$1, shift),
      _shift(palette.$2, shift),
      _shift(palette.$3, shift),
      family.index,
      seed,
    );
  }

  /// Ground, tone and accent of each family.
  static const _palettes = <GenreFamily, (Color, Color, Color)>{
    GenreFamily.metal: (
      Color(0xFF101214),
      Color(0xFFB9C3CD),
      Color(0xFFB3132C),
    ),
    GenreFamily.punk: (Color(0xFF1A1A1A), Color(0xFFFF2E88), Color(0xFFE6FF3A)),
    GenreFamily.hipHop: (
      Color(0xFF1D1130),
      Color(0xFFF2B53A),
      Color(0xFF9B5CFF),
    ),
    GenreFamily.electronic: (
      Color(0xFF06122A),
      Color(0xFF27E3FF),
      Color(0xFFFF3FD2),
    ),
    GenreFamily.ambient: (
      Color(0xFF0E2128),
      Color(0xFF7FD1C7),
      Color(0xFF8A9BFF),
    ),
    GenreFamily.classical: (
      Color(0xFF1C1812),
      Color(0xFFEADBB2),
      Color(0xFFB89A5A),
    ),
    GenreFamily.jazz: (Color(0xFF0D1C3A), Color(0xFFE2A94B), Color(0xFF6FA8FF)),
    GenreFamily.blues: (
      Color(0xFF0B1530),
      Color(0xFF5E8CFF),
      Color(0xFFB7C9FF),
    ),
    GenreFamily.soul: (Color(0xFF2E1411), Color(0xFFFF9E45), Color(0xFFE2456B)),
    GenreFamily.reggae: (
      Color(0xFF0F170E),
      Color(0xFF2FA552),
      Color(0xFFF2C230),
    ),
    GenreFamily.latin: (
      Color(0xFF2A1220),
      Color(0xFFFF6B5A),
      Color(0xFF2EC4B6),
    ),
    GenreFamily.country: (
      Color(0xFF2C1C10),
      Color(0xFFE39A52),
      Color(0xFFF3D08A),
    ),
    GenreFamily.folk: (Color(0xFF1C2416), Color(0xFFA9C77A), Color(0xFFD9A066)),
    GenreFamily.indie: (
      Color(0xFF29242F),
      Color(0xFFC9A9E8),
      Color(0xFFF4B6A6),
    ),
    GenreFamily.rock: (Color(0xFF240C0C), Color(0xFFFF5A36), Color(0xFFFFC145)),
    GenreFamily.pop: (Color(0xFF2A0F30), Color(0xFFFF6FB5), Color(0xFF5EE6FF)),
  };

  /// The tile colours of the design's Genres screen, for other genres.
  static const _grounds = [
    Color(0xFF173A4A),
    Color(0xFF3A1F33),
    Color(0xFF1F3A2B),
    Color(0xFF3D2E16),
    Color(0xFF26264A),
    Color(0xFF401F1F),
    Color(0xFF163B3B),
    Color(0xFF33313A),
  ];

  static Color _shift(Color c, double degrees) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withHue((hsl.hue + degrees) % 360).toColor();
  }

  final GenreFamily family;
  final Color ground;
  final Color tone;
  final Color accent;

  /// The family's index; past [GenreFamily.other] one of the four neutral
  /// motifs (rings, orbs, bands, waves).
  final int motif;
  final int seed;

  /// A stable 32-bit hash; `String.hashCode` may change between runs.
  static int _fnv1a(String s) {
    var h = 0x811c9dc5;
    for (final unit in s.codeUnits) {
      h = ((h ^ unit) * 0x01000193) & 0xFFFFFFFF;
    }
    return h;
  }

  @override
  bool operator ==(Object other) =>
      other is GenreArtStyle && other.seed == seed && other.motif == motif;

  @override
  int get hashCode => Object.hash(seed, motif);
}

class _GenreArtPainter extends CustomPainter {
  _GenreArtPainter(this.style);

  final GenreArtStyle style;

  late Size _size;
  late double _s;
  late math.Random _r;

  double get _w => _size.width;
  double get _h => _size.height;

  @override
  void paint(Canvas canvas, Size size) {
    _size = size;
    _s = size.shortestSide;
    _r = math.Random(style.seed);
    final rect = Offset.zero & size;
    canvas
      ..clipRect(rect)
      ..drawRect(rect, Paint()..color = style.ground);
    // Mirror half the names, so genres of one family differ more.
    if ((style.seed >> 3).isOdd && style.family != GenreFamily.classical) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    switch (style.family) {
      case GenreFamily.metal:
        _metal(canvas);
      case GenreFamily.punk:
        _punk(canvas);
      case GenreFamily.hipHop:
        _hipHop(canvas);
      case GenreFamily.electronic:
        _electronic(canvas);
      case GenreFamily.ambient:
        _ambient(canvas);
      case GenreFamily.classical:
        _classical(canvas);
      case GenreFamily.jazz:
      case GenreFamily.blues:
        _brush(canvas);
      case GenreFamily.soul:
        _sunburst(canvas);
      case GenreFamily.reggae:
        _stripes(canvas);
      case GenreFamily.latin:
        _scallops(canvas);
      case GenreFamily.country:
      case GenreFamily.folk:
        _grain(canvas);
      case GenreFamily.indie:
        _collage(canvas);
      case GenreFamily.rock:
        _bolt(canvas);
      case GenreFamily.pop:
        _confetti(canvas);
      case GenreFamily.other:
        switch (style.motif - GenreFamily.other.index) {
          case 0:
            _rings(canvas);
          case 1:
            _orbs(canvas);
          case 2:
            _bands(canvas);
          default:
            _waves(canvas);
        }
    }
  }

  Paint _stroke(Color c, double width, [double alpha = 1]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = c.withValues(alpha: alpha);

  Paint _fill(Color c, [double alpha = 1]) =>
      Paint()..color = c.withValues(alpha: alpha);

  double _between(double a, double b) => a + _r.nextDouble() * (b - a);

  // Families.

  /// Rock: a jagged lightning bolt with an echo and a few scratches.
  void _bolt(Canvas canvas) {
    for (var i = 0; i < 7; i++) {
      final x = _between(0, _w);
      final y = _between(0, _h);
      canvas.drawLine(
        Offset(x, y),
        Offset(x + _s * 0.18, y - _s * 0.1),
        _stroke(style.accent, _s * 0.012, 0.35),
      );
    }
    final x0 = _w * _between(0.35, 0.65);
    final points = <Offset>[Offset(x0, -_h * 0.05)];
    var left = _r.nextBool();
    for (var i = 1; i <= 5; i++) {
      final x = x0 + (left ? -1 : 1) * _w * _between(0.12, 0.24);
      points.add(Offset(x, _h * (i / 5) * 1.08 - _h * 0.04));
      left = !left;
    }
    Path zigzag(Offset shift) {
      final path = Path()..moveTo(points.first.dx + shift.dx, points.first.dy);
      for (final p in points.skip(1)) {
        path.lineTo(p.dx + shift.dx, p.dy + shift.dy);
      }
      return path;
    }

    canvas
      ..drawPath(
        zigzag(Offset(_s * 0.09, _s * 0.02)),
        _stroke(style.accent, _s * 0.03, 0.8)..strokeJoin = StrokeJoin.miter,
      )
      ..drawPath(
        zigzag(Offset.zero),
        _stroke(style.tone, _s * 0.1)..strokeJoin = StrokeJoin.miter,
      );
  }

  /// Metal: two rows of sharp spikes rising from the bottom, blades above.
  void _metal(Canvas canvas) {
    final apex = Offset(_w * _between(0.3, 0.7), -_h * 0.1);
    for (var i = 0; i < 9; i++) {
      canvas.drawLine(
        apex,
        Offset(_w * i / 8, _h),
        _stroke(style.tone, _s * 0.006, 0.25),
      );
    }
    void spikes(Color c, double minH, double maxH, double alpha) {
      final path = Path()..moveTo(0, _h);
      var x = -_s * 0.05;
      while (x < _w) {
        final width = _s * _between(0.1, 0.2);
        path
          ..lineTo(x, _h)
          ..lineTo(x + width / 2, _h * (1 - _between(minH, maxH)))
          ..lineTo(x + width, _h);
        x += width;
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, _h * (1 - maxH)),
            Offset(0, _h),
            [c.withValues(alpha: alpha), c.withValues(alpha: alpha * 0.25)],
          ),
      );
    }

    spikes(style.accent, 0.35, 0.8, 0.85);
    spikes(style.tone, 0.15, 0.5, 0.95);
  }

  /// Punk: torn, tilted cut-outs over a halftone corner.
  void _punk(Canvas canvas) {
    final corner = Offset(_r.nextBool() ? 0 : _w, _r.nextBool() ? 0 : _h);
    final step = _s * 0.07;
    for (var y = step / 2; y < _h; y += step) {
      for (var x = step / 2; x < _w; x += step) {
        final d = (Offset(x, y) - corner).distance / (_s * 1.1);
        if (d < 1) {
          canvas.drawCircle(
            Offset(x, y),
            step * 0.42 * (1 - d),
            _fill(style.accent, 0.8),
          );
        }
      }
    }
    final colours = [style.tone, style.accent, const Color(0xFFF2F2F2)];
    for (var i = 0; i < 3; i++) {
      final centre = Offset(_w * _between(0.2, 0.8), _h * _between(0.2, 0.8));
      final halfW = _s * _between(0.18, 0.32);
      final halfH = _s * _between(0.08, 0.16);
      final corners = [
        Offset(-halfW, -halfH),
        Offset(halfW, -halfH),
        Offset(halfW, halfH),
        Offset(-halfW, halfH),
      ];
      // Jagged edges: extra jittered points along each side.
      final path = Path();
      for (var c = 0; c < 4; c++) {
        final a = corners[c];
        final b = corners[(c + 1) % 4];
        for (var t = 0; t < 5; t++) {
          final p =
              Offset.lerp(a, b, t / 5)! +
              Offset(_between(-1, 1), _between(-1, 1)) * _s * 0.015;
          if (c == 0 && t == 0) {
            path.moveTo(p.dx, p.dy);
          } else {
            path.lineTo(p.dx, p.dy);
          }
        }
      }
      path.close();
      canvas
        ..save()
        ..translate(centre.dx, centre.dy)
        ..rotate(_between(-0.5, 0.5))
        ..drawPath(path, _fill(colours[i], i == 2 ? 0.85 : 0.95))
        ..restore();
    }
  }

  /// Hip-hop: a record in a corner over a chunky level meter.
  void _hipHop(Canvas canvas) {
    final centre = Offset(_w * (_r.nextBool() ? 0.78 : 0.22), _h * 0.22);
    final radius = _s * 0.42;
    canvas.drawCircle(centre, radius, _fill(style.accent, 0.55));
    for (var i = 1; i < 7; i++) {
      canvas.drawCircle(
        centre,
        radius * (0.35 + i * 0.09),
        _stroke(style.ground, _s * 0.006, 0.6),
      );
    }
    canvas
      ..drawCircle(centre, radius * 0.3, _fill(style.tone))
      ..drawCircle(centre, radius * 0.05, _fill(style.ground));
    const bars = 7;
    final gap = _w * 0.025;
    final barW = (_w - gap * (bars + 1)) / bars;
    final block = _s * 0.07;
    for (var i = 0; i < bars; i++) {
      final count = (_between(0.15, 0.55) * _h / (block + gap)).round() + 1;
      for (var j = 0; j < count; j++) {
        final top = _h - gap - (j + 1) * (block + gap * 0.6);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(gap + i * (barW + gap), top, barW, block),
            Radius.circular(_s * 0.01),
          ),
          _fill(style.tone, j == count - 1 ? 1 : 0.55 + j * 0.06),
        );
      }
    }
  }

  /// Electronic: a neon perspective grid under a square-wave pulse.
  void _electronic(Canvas canvas) {
    final horizon = _h * 0.55;
    final grid = _stroke(style.accent, _s * 0.008, 0.55);
    final vanish = Offset(_w * _between(0.35, 0.65), horizon);
    for (var i = -6; i <= 6; i++) {
      canvas.drawLine(vanish, Offset(vanish.dx + i * _w * 0.22, _h), grid);
    }
    for (var i = 0; i < 7; i++) {
      final t = math.pow(i / 6, 2).toDouble();
      final y = horizon + (_h - horizon) * t;
      canvas.drawLine(Offset(0, y), Offset(_w, y), grid);
    }
    canvas.drawLine(
      Offset(0, horizon),
      Offset(_w, horizon),
      _stroke(style.accent, _s * 0.012, 0.9),
    );
    final base = _h * 0.36;
    final amp = _s * 0.12;
    final path = Path()..moveTo(0, base);
    var x = 0.0;
    var up = _r.nextBool();
    while (x < _w) {
      final step = _w * _between(0.08, 0.18);
      final y = up ? base - amp : base;
      path
        ..lineTo(x, y)
        ..lineTo(x + step, y);
      x += step;
      up = !up;
    }
    canvas
      ..drawPath(
        path,
        _stroke(style.tone, _s * 0.07, 0.18)..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(path, _stroke(style.tone, _s * 0.022));
  }

  /// Ambient: soft glows with no edges.
  void _ambient(Canvas canvas) {
    final colours = [style.tone, style.accent, style.tone, style.accent];
    for (var i = 0; i < 4; i++) {
      final centre = Offset(_w * _between(0, 1), _h * _between(0, 1));
      final radius = _s * _between(0.4, 0.75);
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(centre, radius, [
            colours[i].withValues(alpha: 0.55),
            colours[i].withValues(alpha: 0),
          ]),
      );
    }
  }

  /// Classical: a gently curving staff with a few notes, arcs like a hall.
  void _classical(Canvas canvas) {
    final corner = Offset(_r.nextBool() ? 0 : _w, _h);
    for (var i = 1; i <= 5; i++) {
      canvas.drawCircle(
        corner,
        _s * 0.22 * i,
        _stroke(style.accent, _s * 0.01, 0.55 - i * 0.07),
      );
    }
    final top = _h * _between(0.18, 0.3);
    final gap = _s * 0.055;
    final phase = _between(0, math.pi * 2);
    double curve(double x) =>
        math.sin(phase + x / _w * math.pi * 1.4) * _s * 0.06;
    for (var i = 0; i < 5; i++) {
      final path = Path()..moveTo(0, top + i * gap + curve(0));
      for (var x = 4.0; x <= _w; x += 4) {
        path.lineTo(x, top + i * gap + curve(x));
      }
      canvas.drawPath(path, _stroke(style.tone, _s * 0.008, 0.85));
    }
    for (var n = 0; n < 4; n++) {
      final x = _w * (0.15 + n * 0.22 + _between(-0.03, 0.03));
      final line = _r.nextInt(9);
      final y = top + line * gap / 2 + curve(x);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(-0.35)
        ..drawOval(
          Rect.fromCenter(center: Offset.zero, width: gap * 1.4, height: gap),
          _fill(style.tone),
        )
        ..restore()
        ..drawLine(
          Offset(x + gap * 0.62, y),
          Offset(x + gap * 0.62, y - gap * 3.2),
          _stroke(style.tone, _s * 0.009),
        );
    }
  }

  /// Jazz and blues: loose brush strokes and scattered notes.
  void _brush(Canvas canvas) {
    for (var i = 0; i < 3; i++) {
      final y = _h * (0.2 + i * 0.25 + _between(-0.05, 0.05));
      final path = Path()
        ..moveTo(_w * _between(-0.1, 0.15), y)
        ..cubicTo(
          _w * 0.35,
          y + _s * _between(-0.3, 0.3),
          _w * 0.65,
          y + _s * _between(-0.3, 0.3),
          _w * _between(0.85, 1.1),
          y + _s * _between(-0.15, 0.15),
        );
      canvas.drawPath(
        path,
        _stroke(
          i == 1 ? style.accent : style.tone,
          _s * _between(0.05, 0.11),
          i == 1 ? 0.6 : 0.85,
        )..strokeCap = StrokeCap.round,
      );
    }
    for (var i = 0; i < 6; i++) {
      canvas.drawCircle(
        Offset(_w * _between(0.05, 0.95), _h * _between(0.05, 0.95)),
        _s * _between(0.015, 0.035),
        _fill(style.accent, 0.8),
      );
    }
  }

  /// Soul: a low sun throwing rays.
  void _sunburst(Canvas canvas) {
    final centre = Offset(_w * _between(0.3, 0.7), _h * 1.02);
    const rays = 14;
    final turn = _between(0, math.pi / rays);
    for (var i = 0; i < rays; i += 2) {
      final a0 = math.pi + turn + i * math.pi / rays;
      final a1 = a0 + math.pi / rays;
      final far = _s * 2;
      canvas.drawPath(
        Path()
          ..moveTo(centre.dx, centre.dy)
          ..lineTo(
            centre.dx + math.cos(a0) * far,
            centre.dy + math.sin(a0) * far,
          )
          ..lineTo(
            centre.dx + math.cos(a1) * far,
            centre.dy + math.sin(a1) * far,
          )
          ..close(),
        _fill(style.tone, 0.22),
      );
    }
    final radius = _s * 0.42;
    canvas
      ..drawCircle(
        centre,
        radius,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, centre.dy - radius),
            centre,
            [style.tone, style.accent],
          ),
      )
      ..drawCircle(centre, radius * 1.25, _stroke(style.tone, _s * 0.015, 0.6))
      ..drawCircle(centre, radius * 1.5, _stroke(style.tone, _s * 0.01, 0.35));
  }

  /// Reggae: thick, swaying stripes in green, gold and red.
  void _stripes(Canvas canvas) {
    final colours = [style.tone, style.accent, const Color(0xFFD8382F)];
    final band = _h / 6;
    final phase = _between(0, math.pi * 2);
    for (var i = -1; i < 7; i++) {
      final y0 = i * band;
      final path = Path()..moveTo(0, y0);
      for (var x = 0.0; x <= _w; x += 3) {
        path.lineTo(
          x,
          y0 + math.sin(phase + x / _w * math.pi * 2) * band * 0.45,
        );
      }
      path
        ..lineTo(_w, y0 + band * 2)
        ..lineTo(0, y0 + band * 2)
        ..close();
      canvas.drawPath(path, _fill(colours[(i + 3) % 3], 0.88));
    }
  }

  /// Latin: rows of fan-shaped scallops, like painted tiles.
  void _scallops(Canvas canvas) {
    final radius = _s * 0.16;
    final colours = [style.tone, style.accent, const Color(0xFFFFC94D)];
    final offset = _r.nextInt(3);
    var row = 0;
    for (var y = -radius * 0.2; y < _h + radius; y += radius * 0.8) {
      final shift = row.isOdd ? radius : 0.0;
      var col = 0;
      for (var x = -radius + shift; x < _w + radius; x += radius * 2) {
        final c = colours[(row + col + offset) % 3];
        final centre = Offset(x, y);
        canvas.drawCircle(centre, radius, _fill(c, 0.9));
        for (var k = 1; k < 3; k++) {
          canvas.drawCircle(
            centre,
            radius * (1 - k * 0.3),
            _stroke(style.ground, _s * 0.012, 0.5),
          );
        }
        col++;
      }
      row++;
    }
  }

  /// Folk and country: wood grain around a knot.
  void _grain(Canvas canvas) {
    final knot = Offset(_w * _between(0.25, 0.75), _h * _between(0.3, 0.7));
    final wobble = [for (var k = 0; k < 4; k++) _between(0, math.pi * 2)];
    for (var i = 1; i <= 12; i++) {
      final base = _s * 0.07 * i;
      final path = Path();
      for (var a = 0; a <= 72; a++) {
        final t = a / 72 * math.pi * 2;
        final r =
            base *
            (1 +
                0.12 * math.sin(t * 2 + wobble[0] + i * 0.2) +
                0.06 * math.sin(t * 3 + wobble[1]) +
                0.04 * math.sin(t * 5 + wobble[2] - i * 0.3));
        // Stretched sideways, like a cut plank.
        final p = knot + Offset(math.cos(t) * r * 1.6, math.sin(t) * r * 0.8);
        if (a == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(
        path,
        _stroke(
          i.isEven ? style.tone : style.accent,
          _s * (i.isEven ? 0.018 : 0.01),
          0.85 - i * 0.04,
        ),
      );
    }
    canvas.drawOval(
      Rect.fromCenter(center: knot, width: _s * 0.12, height: _s * 0.07),
      _fill(style.accent, 0.9),
    );
  }

  /// Indie: offset translucent paper squares under film grain.
  void _collage(Canvas canvas) {
    final colours = [style.tone, style.accent, style.tone];
    for (var i = 0; i < 3; i++) {
      final side = _s * _between(0.4, 0.6);
      canvas
        ..save()
        ..translate(_w * _between(0.25, 0.75), _h * _between(0.25, 0.75))
        ..rotate(_between(-0.25, 0.25))
        ..drawRect(
          Rect.fromCenter(center: Offset.zero, width: side, height: side),
          _fill(colours[i], 0.45),
        )
        ..restore();
    }
    final grain = [
      for (var i = 0; i < 400; i++) Offset(_between(0, _w), _between(0, _h)),
    ];
    canvas.drawPoints(
      ui.PointMode.points,
      grain,
      _stroke(const Color(0xFFFFFFFF), _s * 0.008, 0.18)
        ..strokeCap = StrokeCap.round,
    );
  }

  /// Pop: confetti in bright colours around one big bubble.
  void _confetti(Canvas canvas) {
    canvas.drawCircle(
      Offset(_w * _between(0.3, 0.7), _h * _between(0.3, 0.7)),
      _s * 0.36,
      _fill(style.tone, 0.3),
    );
    final colours = [style.tone, style.accent, const Color(0xFFFFD84D)];
    for (var i = 0; i < 26; i++) {
      final c = colours[i % 3];
      final p = Offset(_between(0, _w), _between(0, _h));
      final size = _s * _between(0.03, 0.07);
      switch (i % 3) {
        case 0:
          canvas.drawCircle(p, size / 2, _fill(c));
        case 1:
          canvas
            ..save()
            ..translate(p.dx, p.dy)
            ..rotate(_between(0, math.pi))
            ..drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(
                  center: Offset.zero,
                  width: size * 1.6,
                  height: size * 0.6,
                ),
                Radius.circular(size * 0.3),
              ),
              _fill(c),
            )
            ..restore();
        default:
          canvas.drawCircle(p, size / 2, _stroke(c, _s * 0.012));
      }
    }
  }

  // Neutral motifs for genres outside every family.

  /// Concentric rings around a point near one corner.
  void _rings(Canvas canvas) {
    final centre = Offset(
      _w * (_r.nextBool() ? 0.78 : 0.22),
      _h * (0.15 + _r.nextDouble() * 0.3),
    );
    for (var i = 1; i <= 6; i++) {
      canvas.drawCircle(
        centre,
        _s * 0.14 * i,
        _stroke(style.tone, _s * 0.035, 0.75 - i * 0.1),
      );
    }
    canvas.drawCircle(centre, _s * 0.07, _fill(style.tone, 0.9));
  }

  /// Three overlapping translucent discs.
  void _orbs(Canvas canvas) {
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(
          _w * (0.2 + _r.nextDouble() * 0.6),
          _h * (0.1 + _r.nextDouble() * 0.5),
        ),
        _s * (0.22 + _r.nextDouble() * 0.18),
        _fill(style.tone, 0.28 + i * 0.12),
      );
    }
  }

  /// Diagonal bands of varying width.
  void _bands(Canvas canvas) {
    canvas
      ..save()
      ..translate(_w / 2, _h / 2)
      ..rotate((_r.nextBool() ? 1 : -1) * math.pi / 5);
    final span = _size.longestSide * 1.6;
    var x = -span / 2;
    var i = 0;
    while (x < span / 2) {
      final w = _s * (0.05 + _r.nextDouble() * 0.12);
      if (i.isEven) {
        canvas.drawRect(
          Rect.fromLTWH(x, -span / 2, w, span),
          _fill(style.tone, 0.25 + _r.nextDouble() * 0.5),
        );
      }
      x += w + _s * 0.04;
      i++;
    }
    canvas.restore();
  }

  /// Stacked sine waves in the upper two thirds.
  void _waves(Canvas canvas) {
    final phase = _r.nextDouble() * math.pi * 2;
    final cycles = 1.5 + _r.nextDouble();
    for (var i = 0; i < 6; i++) {
      final y0 = _h * (0.1 + i * 0.1);
      final path = Path()..moveTo(0, y0);
      for (var x = 0.0; x <= _w; x += 2) {
        path.lineTo(
          x,
          y0 +
              math.sin(phase + i * 0.5 + x / _w * cycles * math.pi * 2) *
                  _s *
                  0.06,
        );
      }
      canvas.drawPath(
        path,
        _stroke(style.tone, _s * 0.025, 0.85 - i * 0.11),
      );
    }
  }

  @override
  bool shouldRepaint(_GenreArtPainter old) => old.style != style;
}
