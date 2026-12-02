import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Reveals [text] one letter at a time: each letter rises, fades in and
/// comes into focus slightly after the one before it.
class StaggerText extends StatelessWidget {
  const StaggerText(
    this.text, {
    super.key,
    required this.style,
    this.delay = Duration.zero,
    this.step = const Duration(milliseconds: 45),
  });

  final String text;
  final TextStyle style;

  /// Wait before the first letter starts.
  final Duration delay;

  /// Gap between one letter starting and the next.
  final Duration step;

  @override
  Widget build(BuildContext context) {
    // Screen readers get the whole word, not one letter per node.
    return Semantics(
      label: text,
      child: ExcludeSemantics(
        child: Wrap(
          children: [
            for (final (i, char) in text.characters.indexed)
              Text(char == ' ' ? ' ' : char, style: style)
                  .animate(delay: delay + step * i)
                  .fadeIn(duration: 350.ms)
                  .slideY(
                    begin: 0.6,
                    end: 0,
                    duration: 550.ms,
                    curve: Curves.easeOutCubic,
                  )
                  .blurXY(begin: 8, end: 0, duration: 450.ms),
          ],
        ),
      ),
    );
  }
}
