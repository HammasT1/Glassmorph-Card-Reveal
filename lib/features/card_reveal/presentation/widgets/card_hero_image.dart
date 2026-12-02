import 'package:flutter/material.dart';

import '../../domain/entities/card_entity.dart';

/// The card's photo, shared between the carousel card and the detail page so
/// Flutter can fly it from one to the other when the detail page opens.
class CardHeroImage extends StatelessWidget {
  const CardHeroImage({
    super.key,
    required this.card,
    this.parallax = Offset.zero,
    this.overscan = 1.0,
  });

  final GlassCardEntity card;

  /// How far to shift the photo inside its frame, for depth effects.
  final Offset parallax;

  /// Zoom applied to the photo so a [parallax] shift never shows its edges.
  final double overscan;

  static Object tagFor(GlassCardEntity card) => 'card-image-${card.title}';

  // Corner shapes at each end of the flight: the rounded card, and the
  // detail header with only its bottom corners rounded.
  static const BorderRadius _cardRadius = BorderRadius.all(Radius.circular(26));
  static const BorderRadius _detailRadius = BorderRadius.vertical(
    bottom: Radius.circular(36),
  );

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tagFor(card),
      flightShuttleBuilder: _flightShuttle,
      child: _image(),
    );
  }

  Widget _image() {
    final image = _photo();
    if (parallax == Offset.zero && overscan == 1.0) return image;
    // Shift inside the Hero's own bounds, so the open transition still
    // starts from the card's exact frame.
    return ClipRect(
      child: Transform.translate(
        offset: parallax,
        child: Transform.scale(scale: overscan, child: image),
      ),
    );
  }

  Widget _photo() {
    final accent = Color(card.accentColor);
    return Stack(
      fit: StackFit.expand,
      children: [
        // Shown until the photo arrives (or if it fails), so the card and
        // the flight never show an empty box.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [accent.withValues(alpha: 0.55), const Color(0xFF0B0B14)],
            ),
          ),
        ),
        Image.network(
          card.imageUrl,
          fit: BoxFit.cover,
          color: Colors.black.withValues(alpha: 0.2),
          colorBlendMode: BlendMode.multiply,
          gaplessPlayback: true,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded) return child;
            return AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
              child: child,
            );
          },
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }

  /// Morphs the corner radius during the flight. The route animation runs
  /// 0 -> 1 when opening and 1 -> 0 when closing, so one lerp covers both.
  static Widget _flightShuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final hero = toHeroContext.widget as Hero;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => ClipRRect(
        borderRadius: BorderRadius.lerp(
          _cardRadius,
          _detailRadius,
          Curves.easeInOut.transform(animation.value),
        )!,
        child: child,
      ),
      child: hero.child,
    );
  }
}
