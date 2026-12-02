import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_fonts.dart';
import '../../domain/entities/card_entity.dart';
import 'card_hero_image.dart';

class GlassMorphRevealCard extends StatefulWidget {
  final GlassCardEntity cardData;
  final double depth;
  final bool isFocused;
  final VoidCallback? onCardTap;

  const GlassMorphRevealCard({
    super.key,
    required this.cardData,
    this.depth = 0,
    this.isFocused = false,
    this.onCardTap,
  });

  @override
  State<GlassMorphRevealCard> createState() => _GlassMorphRevealCardState();
}

class _GlassMorphRevealCardState extends State<GlassMorphRevealCard>
    with TickerProviderStateMixin {
  bool isHovered = false;
  bool isFlipped = false;
  bool isFavorite = false;
  Offset tilt = Offset.zero;
  late final AnimationController _sparkle;
  late final AnimationController _flipController;
  late final AnimationController _favoriteController;
  final List<_Particle> _particles = [];

  @override
  void initState() {
    super.initState();
    _sparkle = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _favoriteController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void dispose() {
    _sparkle.dispose();
    _flipController.dispose();
    _favoriteController.dispose();
    super.dispose();
  }

  void _updateTilt(Offset local, Size size) {
    final dx = (local.dx / size.width - 0.5) * 0.9;
    final dy = (local.dy / size.height - 0.5) * 0.9;
    setState(() => tilt = Offset(dx, dy));
  }

  void _handleFlip() {
    setState(() => isFlipped = !isFlipped);
    if (isFlipped) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
  }

  /// Tap opens the card; on a flipped card it turns it face-up first.
  void _handleTap() {
    if (isFlipped) {
      _handleFlip();
    } else {
      widget.onCardTap?.call();
    }
  }

  void _handleDoubleTap() {
    setState(() {
      isFavorite = !isFavorite;
      _particles.clear();
      if (isFavorite) {
        // Generate particles
        for (int i = 0; i < 15; i++) {
          _particles.add(
            _Particle(angle: (i / 15) * 2 * pi, speed: 2.5 + (i % 3) * 0.8),
          );
        }
      }
    });
    _favoriteController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final accent = Color(widget.cardData.accentColor);
        final depthTilt = widget.depth * 0.18;
        final rotationX = (tilt.dy * 0.6) + depthTilt;
        final rotationY = -(tilt.dx * 0.6);
        final translateY = widget.isFocused ? -6.0 : 6.0;

        return MouseRegion(
          onHover: (event) =>
              _updateTilt(event.localPosition, constraints.biggest),
          onExit: (_) => setState(() => tilt = Offset.zero),
          child: GestureDetector(
            onTap: _handleTap,
            onLongPress: _handleFlip,
            onDoubleTap: _handleDoubleTap,
            onTapDown: (_) => setState(() => isHovered = true),
            onTapUp: (_) => setState(() => isHovered = false),
            onPanStart: (details) =>
                _updateTilt(details.localPosition, constraints.biggest),
            onPanEnd: (_) => setState(() {
              isHovered = false;
              tilt = Offset.zero;
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 360),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(
                      alpha: !widget.isFocused
                          ? 0.12
                          : (isHovered ? 0.45 : 0.32),
                    ),
                    blurRadius: isHovered ? 44 : 30,
                    spreadRadius: -4,
                    offset: const Offset(0, 18),
                  ),
                ],
              ),
              child: AnimatedScale(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOut,
                scale: widget.isFocused ? 1.0 : 0.96,
                child: Stack(
                  children: [
                    AnimatedBuilder(
                      animation: _flipController,
                      builder: (context, child) {
                        final angle = _flipController.value * pi;
                        final isBack = angle > pi / 2;
                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0014)
                            ..rotateX(rotationX)
                            ..rotateY(rotationY + angle)
                            ..translate(widget.depth * -18, translateY, 0),
                          // Border is painted on the card itself so it tilts
                          // and flips with it; the boundary stops its
                          // per-frame repaint from redrawing the card.
                          child: CustomPaint(
                            foregroundPainter: _GlowBorderPainter(
                              rotation: _sparkle,
                              accent: accent,
                              active: widget.isFocused,
                            ),
                            child: RepaintBoundary(
                              child: isBack
                                  ? Transform(
                                      alignment: Alignment.center,
                                      transform: Matrix4.rotationY(pi),
                                      child: _buildCardBack(accent),
                                    )
                                  : _buildCardBody(accent),
                            ),
                          ),
                        );
                      },
                    ),
                    if (isFavorite && _particles.isNotEmpty)
                      AnimatedBuilder(
                        animation: _favoriteController,
                        builder: (context, _) => CustomPaint(
                          painter: _ParticlePainter(
                            particles: _particles,
                            progress: _favoriteController.value,
                            color: accent,
                          ),
                          size: Size(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          ),
                        ),
                      ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 300),
                        scale: isFavorite ? 1.2 : 1.0,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: isFavorite ? 1.0 : 0.4,
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.redAccent : Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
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

  Widget _buildCardBody(Color accent) {
    // Layers move by different amounts as the card swipes or tilts: the
    // photo drifts against the motion and the glass floats with it, which
    // reads as depth. `depth` is 0 for the card in focus.
    final depth = widget.depth.clamp(-1.0, 1.0);
    final imageShift = Offset(-depth * 30 - tilt.dx * 16, -tilt.dy * 16);
    final panelShift = Offset(depth * 14 + tilt.dx * 10, tilt.dy * 8);
    final chipShift = Offset(depth * 8 + tilt.dx * 6, tilt.dy * 5);

    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Stack(
        children: [
          Positioned.fill(
            child: CardHeroImage(
              card: widget.cardData,
              parallax: imageShift,
              overscan: 1.25,
            ),
          ),
          // Shade the top and bottom so badges and panel text always read.
          Positioned.fill(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 420),
              opacity: isHovered ? 1 : 0.85,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x33000000),
                      Color(0x00000000),
                      Color(0x99000000),
                    ],
                    stops: [0, 0.45, 1],
                  ),
                ),
              ),
            ),
          ),
          // Bigger than the card so its sliding edge never shows as a band.
          Positioned.fill(
            left: -40,
            top: -40,
            right: -40,
            bottom: -40,
            child: AnimatedBuilder(
              animation: _sparkle,
              builder: (context, _) {
                final shimmer = (1 - (tilt.dx.abs() + tilt.dy.abs())).clamp(
                  0.0,
                  1.0,
                );
                return Transform.translate(
                  offset: Offset(_sparkle.value * 30 - 15, -20),
                  child: Opacity(
                    opacity: 0.25 + shimmer * 0.35,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.0),
                            Colors.white.withValues(alpha: 0.25),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 14,
            right: 14,
            child: Transform.translate(
              offset: chipShift,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: isHovered ? 1 : 0.85,
                child: _frosted(
                  radius: 12,
                  blur: 10,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accent,
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.6),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        "ACTIVE",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Transform.translate(
              offset: panelShift,
              child: _frosted(
                radius: 20,
                blur: isHovered ? 24 : 18,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Syne is wide: shrink long titles rather than breaking
                    // a word across lines on narrow cards.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        widget.cardData.title,
                        maxLines: 1,
                        style: const TextStyle(
                          fontFamily: AppFonts.display,
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          height: 1.1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.cardData.subtitle,
                      style: TextStyle(
                        color: accent,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 320),
                      opacity: isHovered ? 1 : 0.8,
                      child: Text(
                        widget.cardData.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          height: 1.35,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Chips shrink and fade out long words instead of
                    // pushing past the panel on narrow cards. Space is
                    // shared by tag length (+ padding), so chips that fit
                    // are shown whole rather than split 50/50.
                    Row(
                      children: widget.cardData.tags.take(2).map((tag) {
                        return Flexible(
                          flex: tag.length + 4,
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Text(
                              tag.toUpperCase(),
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.fade,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Frosted glass: blurs whatever is behind it, under a faint white sheen
  /// and a hairline edge.
  Widget _frosted({
    required Widget child,
    required double radius,
    required double blur,
    required EdgeInsets padding,
  }) {
    final shape = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: shape,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.18),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildCardBack(Color accent) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [accent.withOpacity(0.3), Colors.black.withOpacity(0.85)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome, color: accent, size: 24),
                      const SizedBox(width: 10),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            widget.cardData.title,
                            maxLines: 1,
                            style: const TextStyle(
                              fontFamily: AppFonts.display,
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "DESCRIPTION",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.cardData.description,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.4,
                    ),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "PROPERTIES",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...widget.cardData.tags.map(
                    (tag) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: accent,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              tag,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                letterSpacing: 0.8,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: accent.withOpacity(0.5)),
                        gradient: LinearGradient(
                          colors: [
                            accent.withOpacity(0.2),
                            accent.withOpacity(0.1),
                          ],
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.touch_app,
                            color: Colors.white70,
                            size: 14,
                          ),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              "TAP TO FLIP BACK",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Particle {
  final double angle;
  final double speed;
  _Particle({required this.angle, required this.speed});
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  final Color color;

  _ParticlePainter({
    required this.particles,
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final paint = Paint()..color = color;

    for (final particle in particles) {
      final distance = progress * 100 * particle.speed;
      final x = centerX + cos(particle.angle) * distance;
      final y = centerY + sin(particle.angle) * distance;
      final opacity = (1 - progress).clamp(0.0, 1.0);
      final size = 4 + (1 - progress) * 6;

      paint.color = color.withOpacity(opacity * 0.8);
      canvas.drawCircle(Offset(x, y), size, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter oldDelegate) => true;
}

/// Two comets of light chasing around the edge of the focused card; side
/// cards get a faint static outline instead.
class _GlowBorderPainter extends CustomPainter {
  _GlowBorderPainter({
    required this.rotation,
    required this.accent,
    required this.active,
  }) : super(repaint: active ? rotation : null);

  /// 0..1, one full lap per cycle.
  final Animation<double> rotation;
  final Color accent;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.75),
      const Radius.circular(26),
    );

    if (!active) {
      canvas.drawRRect(
        rrect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withValues(alpha: 0.12),
      );
      return;
    }

    final clear = accent.withValues(alpha: 0);
    final shader = SweepGradient(
      colors: [
        clear, accent, Colors.white, accent, clear, //
        clear, accent, Colors.white, accent, clear,
      ],
      stops: const [0, 0.1, 0.15, 0.2, 0.3, 0.5, 0.6, 0.65, 0.7, 0.8],
      transform: GradientRotation(rotation.value * 2 * pi),
    ).createShader(Offset.zero & size);

    // Soft halo, then a crisp line on top, then a faint full outline so the
    // edge never disappears between the comets.
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..shader = shader
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..shader = shader,
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: 0.10),
    );
  }

  @override
  bool shouldRepaint(_GlowBorderPainter old) =>
      old.accent != accent || old.active != active || old.rotation != rotation;
}
