import 'package:material_ui/material_ui.dart';

/// Centralized motion tokens & reduce-motion helpers for LIKA Mobile.
/// All UI animations are strictly finite so widget tests and low-end devices stay responsive.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 240);
  static const Duration page = Duration(milliseconds: 260);
  static const Duration entrance = Duration(milliseconds: 340);

  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutBack;

  static bool reduceMotion(BuildContext context) {
    final mq = MediaQuery.maybeOf(context);
    return (mq?.disableAnimations ?? false) ||
        (mq?.accessibleNavigation ?? false);
  }

  static Duration durationOrZero(BuildContext context, Duration target) =>
      reduceMotion(context) ? Duration.zero : target;
}

/// Finite fade + subtle vertical slide-in entrance respecting Reduce Motion.
class LikaFadeSlideIn extends StatelessWidget {
  const LikaFadeSlideIn({
    super.key,
    required this.child,
    this.offsetY = 12,
    this.duration = AppMotion.entrance,
  });

  final Widget child;
  final double offsetY;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduceMotion(context)) {
      return child;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: AppMotion.easeOut,
      builder: (context, t, inner) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * offsetY),
          child: inner,
        ),
      ),
      child: child,
    );
  }
}
