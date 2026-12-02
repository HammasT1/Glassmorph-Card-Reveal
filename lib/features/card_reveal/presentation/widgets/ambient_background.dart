import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Colours shown while the cards are still loading.
const List<Color> _fallbackAccents = [
  Color(0xFF7C83FD),
  Color(0xFFFF7AC7),
  Color(0xFF5BF4FF),
];

/// Blends between neighbouring card accents for a fractional page position,
/// so colours shift smoothly mid-swipe instead of jumping per card.
Color accentAt(List<Color> accents, double page) {
  if (accents.isEmpty) return _fallbackAccents.first;
  final p = page.clamp(0.0, (accents.length - 1).toDouble());
  final i = p.floor();
  final next = math.min(i + 1, accents.length - 1);
  return Color.lerp(accents[i], accents[next], p - i)!;
}

Color _shiftHue(Color color, double degrees) {
  final hsl = HSLColor.fromColor(color);
  return hsl.withHue((hsl.hue + degrees) % 360).toColor();
}

/// Full-screen backdrop of soft colour glows that follow the card in focus,
/// plus a slowly twinkling starfield in dark mode.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({
    super.key,
    required this.page,
    required this.accents,
    required this.isDark,
  });

  /// Current (fractional) carousel page.
  final ValueListenable<double> page;

  /// Accent colour of each card, in carousel order.
  final List<Color> accents;

  final bool isDark;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  late Listenable _repaint;
  final List<_Star> _stars = _Star.generate(count: 90, seed: 7);

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
    _repaint = Listenable.merge([widget.page, _clock]);
  }

  @override
  void didUpdateWidget(AmbientBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page) {
      _repaint = Listenable.merge([widget.page, _clock]);
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Repaints every frame, so keep it on its own layer and never rebuild
    // widgets for it - the painter listens to the page and clock directly.
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _AmbientPainter(
          page: widget.page,
          clock: _clock,
          accents: widget.accents.isEmpty ? _fallbackAccents : widget.accents,
          isDark: widget.isDark,
          stars: _stars,
          repaint: _repaint,
        ),
      ),
    );
  }
}

class _AmbientPainter extends CustomPainter {
  _AmbientPainter({
    required this.page,
    required this.clock,
    required this.accents,
    required this.isDark,
    required this.stars,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final ValueListenable<double> page;
  final Animation<double> clock;
  final List<Color> accents;
  final bool isDark;
  final List<_Star> stars;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final position = page.value;
    // One full turn per clock cycle; only whole multiples of `t` are used
    // below so the loop is seamless when the controller wraps around.
    final t = clock.value * 2 * math.pi;
    final w = size.width;
    final h = size.height;
    final reach = math.max(w, h);

    final primary = accentAt(accents, position);
    final secondary = position >= accents.length - 1
        ? _shiftHue(primary, -35)
        : accentAt(accents, position + 1);
    final tertiary = _shiftHue(primary, 40);
    final strength = isDark ? 0.42 : 0.30;

    _glow(
      canvas,
      center: Offset(
        w * (0.10 + 0.06 * math.sin(t)),
        h * (0.10 + 0.04 * math.cos(t)),
      ),
      radius: reach * 0.55,
      color: primary,
      alpha: strength,
    );
    _glow(
      canvas,
      center: Offset(
        w * (0.95 + 0.05 * math.cos(2 * t)),
        h * (0.42 + 0.05 * math.sin(t)),
      ),
      radius: reach * 0.45,
      color: secondary,
      alpha: strength * 0.85,
    );
    _glow(
      canvas,
      center: Offset(
        w * (0.35 + 0.08 * math.sin(2 * t)),
        h * (1.02 + 0.03 * math.cos(t)),
      ),
      radius: reach * 0.50,
      color: tertiary,
      alpha: strength * 0.8,
    );

    if (isDark) _paintStars(canvas, size, position, t, primary);
  }

  void _glow(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
    required double alpha,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: alpha),
          color.withValues(alpha: alpha * 0.35),
          color.withValues(alpha: 0),
        ],
        stops: const [0, 0.45, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  void _paintStars(
    Canvas canvas,
    Size size,
    double position,
    double t,
    Color tint,
  ) {
    final paint = Paint();
    for (final star in stars) {
      // Nearer stars drift further while swiping, which gives depth.
      final x = (star.x * size.width - position * 16 * star.depth) % size.width;
      final y = star.y * size.height;
      final twinkle = 0.5 + 0.5 * math.sin(t * star.speed + star.phase);
      final alpha = (0.10 + 0.6 * twinkle * star.depth).clamp(0.0, 1.0);
      final base = star.tinted ? tint : Colors.white;
      paint.color = base.withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), star.radius, paint);
    }
  }

  @override
  bool shouldRepaint(_AmbientPainter old) =>
      old.isDark != isDark ||
      old.page != page ||
      old.clock != clock ||
      old.stars != stars ||
      !listEquals(old.accents, accents);
}

class _Star {
  const _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.depth,
    required this.phase,
    required this.speed,
    required this.tinted,
  });

  final double x;
  final double y;
  final double radius;
  final double depth;
  final double phase;

  /// Whole number so the twinkle loops seamlessly with the clock.
  final int speed;

  /// Takes the current card's accent instead of white.
  final bool tinted;

  static List<_Star> generate({required int count, required int seed}) {
    final rnd = math.Random(seed);
    return List.generate(count, (i) {
      final depth = 0.3 + rnd.nextDouble() * 0.7;
      return _Star(
        x: rnd.nextDouble(),
        y: rnd.nextDouble(),
        radius: 0.4 + depth * 1.1,
        depth: depth,
        phase: rnd.nextDouble() * 2 * math.pi,
        speed: 1 + rnd.nextInt(3),
        tinted: i % 6 == 0,
      );
    });
  }
}
