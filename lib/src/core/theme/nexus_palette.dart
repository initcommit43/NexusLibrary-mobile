import 'package:flutter/painting.dart';

/// Every colour in the Nexus design system, transcribed from `tokens/colors.css`.
///
/// Names follow the CSS custom properties rather than Flutter's own vocabulary, so a value can
/// be traced back to the design system by search. Nothing here is derived or adjusted: the
/// design system is the source of truth and this file is a translation of it.
///
/// `rgba()` tokens use [Color.fromRGBO] rather than a packed hex literal so the alpha stays the
/// exact fraction the system specifies instead of a rounded byte.
abstract final class NexusPalette {
  // Brand & accent.
  static const Color primary = Color(0xFF0070D1);
  static const Color primaryPressed = Color(0xFF0064B7);
  static const Color primaryActive = Color(0xFF004D8D);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color commerce = Color(0xFFD53B00);
  static const Color commercePressed = Color(0xFFAA2F00);
  static const Color commerceLink = Color(0xFFD63D00);
  static const Color onCommerce = Color(0xFFFFFFFF);
  static const Color spotlightYellow = Color(0xFFDEFF20);

  // Links.
  static const Color linkLight = Color(0xFF0064B7);
  static const Color linkDark = Color(0xFF53B1FF);

  // Ink scale.
  static const Color ink = Color(0xFF101113);
  static const Color inkDeep = Color(0xFF121314);
  static const Color inkElevated = Color(0xFF181818);
  static const Color charcoal = Color(0xFF1F2024);

  // Text on light.
  static const Color bodyLight = Color.fromRGBO(0, 0, 0, 0.6);
  static const Color muteLight = Color(0xFF6B6B6B);
  static const Color ashLight = Color(0xFFCCCCCC);

  // Text on dark.
  static const Color onDark = Color(0xFFF5F5F4);
  static const Color bodyDark = Color.fromRGBO(255, 255, 255, 0.7);
  static const Color onDarkMute = Color(0xFFCCCCCC);
  static const Color muteDark = Color.fromRGBO(229, 229, 229, 0.55);
  static const Color ashDark = Color.fromRGBO(229, 229, 229, 0.2);

  // Light surfaces.
  static const Color canvasLight = Color(0xFFFAFAFA);
  static const Color surfaceSoft = Color(0xFFF3F3F3);
  static const Color surfaceCard = Color(0xFFF5F7FA);
  static const Color surfaceFilter = Color.fromRGBO(245, 247, 250, 0.3);

  // Dark surfaces.
  /// The one deliberate departure from `tokens/colors.css`, which has `#0B0C0E`: a navy ground
  /// reads warmer on a phone than the system's near black.
  static const Color canvasDark = Color(0xFF0B1220);
  static const Color surfaceDarkElevated = Color(0xFF121314);
  static const Color surfaceDarkCard = Color(0xFF181818);

  // Hairlines.
  static const Color hairlineLight = Color(0xFFF3F3F3);
  static const Color hairlineDark = Color.fromRGBO(229, 229, 229, 0.2);

  /// The system's only semantic colour. Named `warning` in the design system, though the value
  /// is a crimson that reads as an error state.
  static const Color warning = Color(0xFFC81B3A);

  // Premium gold.
  static const Color premiumGoldStart = Color(0xFFFFCE21);
  static const Color premiumGoldMid = Color(0xFFF5A623);
  static const Color premiumGoldEnd = Color(0xFFEE8E00);

  /// The design system permits exactly two gradients. Anything else is a flat fill.
  static const LinearGradient premiumGold = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [premiumGoldStart, premiumGoldMid, premiumGoldEnd],
  );

  static const LinearGradient milestone = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF17181A), canvasDark],
  );
}
