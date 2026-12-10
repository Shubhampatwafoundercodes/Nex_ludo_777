import 'package:flutter/material.dart';

/// Smooth, high-performance page route with Fade + Subtle Scale transition.
class SmoothPageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;

  SmoothPageRoute({
    required this.child,
    super.settings,
  }) : super(
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curveAnimation = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );

            return FadeTransition(
              opacity: curveAnimation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.96, end: 1.0).animate(curveAnimation),
                child: child,
              ),
            );
          },
        );
}

/// ── Helper Navigation Shortcuts ────────────────────────────────
Future<T?> navigateSmooth<T>(BuildContext context, Widget target) {
  return Navigator.push<T>(
    context,
    SmoothPageRoute(child: target),
  );
}

Future<T?> navigateSmoothReplacement<T, TO>(BuildContext context, Widget target) {
  return Navigator.pushReplacement<T, TO>(
    context,
    SmoothPageRoute(child: target),
  );
}

Future<T?> navigateSmoothAndRemoveUntil<T>(BuildContext context, Widget target) {
  return Navigator.pushAndRemoveUntil<T>(
    context,
    SmoothPageRoute(child: target),
    (route) => false,
  );
}
