import 'package:flutter/material.dart';

/// Clips a stable child during expansion, preserving its form and scroll state.
class AnimatedReveal extends StatelessWidget {
  const AnimatedReveal({
    super.key,
    required this.expanded,
    required this.child,
  });

  final bool expanded;
  final Widget child;

  static Duration durationOf(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !expanded,
      child: ExcludeFocus(
        excluding: !expanded,
        child: ExcludeSemantics(
          excluding: !expanded,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: expanded ? 1 : 0, end: expanded ? 1 : 0),
            duration: durationOf(context),
            curve: Curves.easeInOutCubic,
            child: child,
            builder: (context, value, child) => ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: value,
                child: Opacity(opacity: value, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
