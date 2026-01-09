import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../domain/entities/card_entity.dart';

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
    widget.onCardTap?.call();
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
            onTap: _handleFlip,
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
                gradient: LinearGradient(
                  colors: [
                    accent.withOpacity(isHovered ? 0.55 : 0.25),
                    Colors.white.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withOpacity(isHovered ? 0.38 : 0.2),
                    blurRadius: isHovered ? 38 : 22,
                    spreadRadius: 2,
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
                          child: isBack
                              ? Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.rotationY(pi),
                                  child: _buildCardBack(accent),
                                )
                              : _buildCardBody(accent),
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(widget.cardData.imageUrl),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withOpacity(0.2),
                    BlendMode.multiply,
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: isHovered ? 16 : 8,
                sigmaY: isHovered ? 16 : 8,
              ),
              child: Container(color: Colors.transparent),
            ),
          ),
          Positioned.fill(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 420),
              opacity: isHovered ? 0.55 : 0.35,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.08),
                      Colors.black.withOpacity(0.6),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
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
                            Colors.white.withOpacity(0.0),
                            Colors.white.withOpacity(0.25),
                            Colors.white.withOpacity(0.0),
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
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: isHovered ? 1 : 0.7,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.18)),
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
                            color: accent.withOpacity(0.6),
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
          Positioned(
            left: 18,
            right: 18,
            bottom: 20,
            child: AnimatedSlide(
              offset: isHovered ? Offset.zero : const Offset(0, 0.1),
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutCubic,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.cardData.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.cardData.subtitle,
                    style: TextStyle(
                      color: accent.withOpacity(0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 320),
                    opacity: isHovered ? 1 : 0.7,
                    child: Text(
                      widget.cardData.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        height: 1.35,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: widget.cardData.tags.take(2).map((tag) {
                      return Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.14),
                          ),
                        ),
                        child: Text(
                          tag.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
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
                        child: Text(
                          widget.cardData.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2,
                          ),
                          overflow: TextOverflow.ellipsis,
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
                          Text(
                            "TAP TO FLIP BACK",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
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
