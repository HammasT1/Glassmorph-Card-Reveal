import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_fonts.dart';
import '../../domain/entities/card_entity.dart';
import '../bloc/card_cubit.dart';
import '../widgets/ambient_background.dart';
import 'card_detail_page.dart';
import '../widgets/glass_morph_card.dart';

class GlassCardPage extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;
  const GlassCardPage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  State<GlassCardPage> createState() => _GlassCardPageState();
}

class _GlassCardPageState extends State<GlassCardPage> {
  late final PageController _pageController;
  final ValueNotifier<double> _page = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.76);
    _pageController.addListener(_handleScroll);
  }

  void _handleScroll() => _page.value = _pageController.page ?? _page.value;

  @override
  void dispose() {
    _pageController.removeListener(_handleScroll);
    _pageController.dispose();
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          Positioned.fill(
            child: BlocBuilder<CardCubit, List<GlassCardEntity>>(
              builder: (context, cards) => AmbientBackground(
                page: _page,
                accents: [for (final card in cards) Color(card.accentColor)],
                isDark: widget.isDark,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: BlocBuilder<CardCubit, List<GlassCardEntity>>(
                builder: (context, cards) {
                  if (cards.isEmpty) return _buildLoader();

                  return Stack(
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Header(
                              total: cards.length,
                              isDark: widget.isDark,
                              onToggleTheme: widget.onToggleTheme,
                            ),
                            const SizedBox(height: 18),
                            Expanded(child: _buildCarousel(cards)),
                            const SizedBox(height: 18),
                            // On short screens or with large system text the
                            // panel could squeeze the carousel to nothing and
                            // overflow the page. Cap it and let it scroll.
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: constraints.maxHeight * 0.4,
                              ),
                              child: SingleChildScrollView(
                                // Keep the panel's glow visible.
                                clipBehavior: Clip.none,
                                child: _InfoPanel(
                                  cards: cards,
                                  page: _page,
                                  isDark: widget.isDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned.fill(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _NavArrowButton(
                              icon: Icons.arrow_back_ios_rounded,
                              onPressed: () {
                                if (_pageController.page! > 0) {
                                  _pageController.previousPage(
                                    duration: const Duration(milliseconds: 500),
                                    curve: Curves.easeInOutCubic,
                                  );
                                }
                              },
                              isDark: widget.isDark,
                            ),
                            _NavArrowButton(
                              icon: Icons.arrow_forward_ios_rounded,
                              onPressed: () {
                                if (_pageController.page! < cards.length - 1) {
                                  _pageController.nextPage(
                                    duration: const Duration(milliseconds: 500),
                                    curve: Curves.easeInOutCubic,
                                  );
                                }
                              },
                              isDark: widget.isDark,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoader() => const Center(child: CircularProgressIndicator());

  /// Tapping the card in focus opens it; tapping a side card brings it to
  /// the centre first, so a stray tap never opens the wrong one.
  void _onCardTap(List<GlassCardEntity> cards, int index) {
    final current = (_pageController.page ?? 0).round();
    if (index != current) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
      return;
    }
    Navigator.of(context).push(CardDetailPage.route(cards[index]));
  }

  Widget _buildCarousel(List<GlassCardEntity> cards) {
    return ValueListenableBuilder<double>(
      valueListenable: _page,
      builder: (context, position, _) {
        return PageView.builder(
          controller: _pageController,
          physics: const BouncingScrollPhysics(),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final delta = position - index;
            final isFocused = delta.abs() < 0.5;
            return Transform.translate(
              offset: Offset(delta * -22, 0),
              child:
                  GlassMorphRevealCard(
                        cardData: cards[index],
                        depth: delta,
                        isFocused: isFocused,
                        onCardTap: () => _onCardTap(cards, index),
                      )
                      .animate(delay: Duration(milliseconds: 60 * index))
                      .fadeIn(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOut,
                      )
                      .move(
                        begin: const Offset(0, 22),
                        end: Offset.zero,
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOut,
                      ),
            );
          },
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final int total;
  final bool isDark;
  final VoidCallback onToggleTheme;
  const _Header({
    required this.total,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.onBackground;
    final secondary = primary.withOpacity(0.65);
    final chipColor = isDark
        ? Colors.white.withOpacity(0.08)
        : Colors.black.withOpacity(0.06);
    final chipBorder = isDark
        ? Colors.white.withOpacity(0.12)
        : Colors.black.withOpacity(0.12);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Always the same two lines, scaled down on narrow screens,
              // so the wide display font never truncates the name.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  "Glass Morph\nGallery",
                  maxLines: 2,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontFamily: AppFonts.display,
                    color: primary,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Tap to explore, hold to flip.",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: secondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: chipColor,
            border: Border.all(color: chipBorder),
          ),
          child: Column(
            children: [
              Text(
                "$total",
                style: TextStyle(
                  fontFamily: AppFonts.display,
                  color: primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text("Cards", style: TextStyle(color: secondary, fontSize: 11)),
            ],
          ),
        ),
        const SizedBox(width: 10),
        IconButton(
          onPressed: onToggleTheme,
          icon: Icon(isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round),
          color: primary,
          tooltip: isDark ? "Switch to light" : "Switch to dark",
        ),
      ],
    );
  }
}

class _InfoPanel extends StatelessWidget {
  final List<GlassCardEntity> cards;
  final ValueNotifier<double> page;
  final bool isDark;
  const _InfoPanel({
    required this.cards,
    required this.page,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.onBackground;
    final secondary = primary.withOpacity(0.65);
    final panelColor = isDark
        ? Colors.white.withOpacity(0.06)
        : Colors.black.withOpacity(0.04);
    final panelBorder = isDark
        ? Colors.white.withOpacity(0.09)
        : Colors.black.withOpacity(0.08);

    return ValueListenableBuilder<double>(
      valueListenable: page,
      builder: (context, position, _) {
        final index =
            position.round().toInt().clamp(0, max(0, cards.length - 1)) as int;
        final current = cards[index];

        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: panelColor,
            border: Border.all(color: panelBorder),
            boxShadow: [
              BoxShadow(
                color: Color(current.accentColor).withOpacity(0.15),
                blurRadius: 32,
                spreadRadius: 4,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Color(current.accentColor),
                          Color(current.accentColor).withOpacity(0.4),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      current.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                current.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: secondary, height: 1.4),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: current.tags
                    .map((tag) => _TagChip(tag: tag, isDark: isDark))
                    .toList(),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MetricBar(
                      label: "Luminosity",
                      value: 0.55 + (index % 3) * 0.12,
                      color: Color(current.accentColor),
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _MetricBar(
                      label: "Depth",
                      value: 0.48 + (index % 2) * 0.18,
                      color: Color(current.accentColor).withOpacity(0.8),
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TagChip extends StatelessWidget {
  final String tag;
  final bool isDark;
  const _TagChip({required this.tag, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.onBackground;
    final bg = isDark
        ? Colors.white.withOpacity(0.05)
        : Colors.black.withOpacity(0.05);
    final border = isDark
        ? Colors.white.withOpacity(0.12)
        : Colors.black.withOpacity(0.1);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: bg,
        border: Border.all(color: border),
      ),
      child: Text(
        tag,
        style: TextStyle(color: primary, fontSize: 12, letterSpacing: 0.7),
      ),
    );
  }
}

class _MetricBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final bool isDark;
  const _MetricBar({
    required this.label,
    required this.value,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(
      context,
    ).colorScheme.onBackground.withOpacity(0.7);
    final bg = isDark
        ? Colors.white.withOpacity(0.08)
        : Colors.black.withOpacity(0.08);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: textColor, fontSize: 11)),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            minHeight: 7,
            backgroundColor: bg,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _NavArrowButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool isDark;

  const _NavArrowButton({
    required this.icon,
    required this.onPressed,
    required this.isDark,
  });

  @override
  State<_NavArrowButton> createState() => _NavArrowButtonState();
}

class _NavArrowButtonState extends State<_NavArrowButton> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.onBackground;
    final bgColor = widget.isDark
        ? Colors.white.withOpacity(0.08)
        : Colors.black.withOpacity(0.06);
    final borderColor = widget.isDark
        ? Colors.white.withOpacity(0.12)
        : Colors.black.withOpacity(0.12);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: MouseRegion(
        onEnter: (_) => setState(() => isHovered = true),
        onExit: (_) => setState(() => isHovered = false),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: isHovered ? bgColor.withOpacity(1.5) : bgColor,
              border: Border.all(
                color: isHovered ? primary.withOpacity(0.3) : borderColor,
              ),
              boxShadow: isHovered
                  ? [
                      BoxShadow(
                        color: primary.withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 2,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : [],
            ),
            child: AnimatedScale(
              duration: const Duration(milliseconds: 250),
              scale: isHovered ? 1.1 : 1.0,
              child: Icon(
                widget.icon,
                color: primary.withOpacity(isHovered ? 1.0 : 0.7),
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
