import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Centralized Design Tokens for TaskHub TI-3E
class AppColors {
  AppColors._();

  // Primary Electric Blue Palette (Centralized from Color(0xFF0284C7))
  static const Color primary = Color(0xFF0284C7);
  static const Color primaryDark = Color(0xFF0369A1);
  static const Color primaryLight = Color(0xFF38BDF8);
  static const Color primaryAccent = Color(0xFF0EA5E9);
  static const Color primarySurface = Color(0xFFE0F2FE);
  static const Color primaryBgLight = Color(0xFFF0F9FF);
  static const Color primaryMuted = Color(0xFFBAE6FD);

  // Common Gradients
  static const List<Color> primaryGradient = [
    Color(0xFF0369A1),
    Color(0xFF0284C7),
    Color(0xFF38BDF8),
  ];

  static const List<Color> primaryGradientTwo = [
    Color(0xFF0284C7),
    Color(0xFF38BDF8),
  ];

  // Secondary & Accents
  static const Color accentBlue = Color(0xFF0284C7);
  static const Color accentBlueLight = Color(0xFF38BDF8);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerLight = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);

  // Neutral & Surfaces
  static const Color darkBg = Color(0xFF0F172A);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF334155);
  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color lightCard = Colors.white;
  static const Color lightBorder = Color(0xFFE2E8F0);
}

/// Standardized Border Radius Tokens
class AppRadius {
  AppRadius._();

  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  static const BorderRadius rXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius rSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius rMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius rLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius rXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius rXxl = BorderRadius.all(Radius.circular(xxl));

  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
  static const BorderRadius appBarBottom = BorderRadius.vertical(
    bottom: Radius.circular(xxl),
  );
}

/// Tactile Haptic Feedback Helpers
class AppHaptics {
  AppHaptics._();

  /// Light click for minor taps (tabs, filter chips, category cards)
  static void light() {
    HapticFeedback.lightImpact();
  }

  /// Selection click for toggles, picker items, and dropdown selections
  static void selection() {
    HapticFeedback.selectionClick();
  }

  /// Medium impact for primary actions (submit task, confirm complete, open modals)
  static void medium() {
    HapticFeedback.mediumImpact();
  }

  /// Heavy impact for destructive actions (delete task, logout)
  static void heavy() {
    HapticFeedback.heavyImpact();
  }
}

/// Smooth and modern page navigation transitions
class AppPageTransitions {
  AppPageTransitions._();

  /// Creates a Route with smooth fade and upward slide transition
  static PageRouteBuilder<T> slideFade<T>(
    Widget page, {
    Duration duration = const Duration(milliseconds: 320),
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration,
      reverseTransitionDuration: const Duration(milliseconds: 260),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        return FadeTransition(
          opacity: curvedAnimation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.05),
              end: Offset.zero,
            ).animate(curvedAnimation),
            child: child,
          ),
        );
      },
    );
  }

  /// Push with slide + fade and haptic feedback
  static Future<T?> push<T>(BuildContext context, Widget page) {
    AppHaptics.light();
    return Navigator.push<T>(context, slideFade<T>(page));
  }

  /// Push replacement with slide + fade
  static Future<T?> pushReplacement<T, TO>(BuildContext context, Widget page) {
    AppHaptics.light();
    return Navigator.pushReplacement<T, TO>(context, slideFade<T>(page));
  }
}
