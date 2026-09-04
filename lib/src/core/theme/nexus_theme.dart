import 'package:flutter/material.dart';

import 'nexus_colors.dart';
import 'nexus_palette.dart';
import 'nexus_type.dart';

/// Assembles the design system's tokens into the two [ThemeData] objects the app runs on.
///
/// The token classes are the source of truth. This file only arranges them into the shapes
/// Material insists on — a [ColorScheme] and a [TextTheme] — so that stock widgets pick up the
/// system without every screen restating it. Where Material's slot names and the system's names
/// disagree, [NexusColors] carries the system's own vocabulary and should be preferred.
abstract final class NexusTheme {
  static ThemeData light() => _build(Brightness.light, NexusColors.light());

  static ThemeData dark() => _build(Brightness.dark, NexusColors.dark());

  static ThemeData _build(Brightness brightness, NexusColors colors) {
    return ThemeData(
      brightness: brightness,
      colorScheme: _scheme(brightness, colors),
      textTheme: _textTheme(colors),
      extensions: <ThemeExtension<dynamic>>[colors],
      scaffoldBackgroundColor: colors.pageSurface,
      fontFamily: NexusType.fontFamily,
    );
  }

  /// Maps the palette onto Material's roles. `secondary` takes the commerce accent because it
  /// is the system's only second action colour; `error` takes `--color-warning`, the only
  /// semantic token defined.
  static ColorScheme _scheme(Brightness brightness, NexusColors colors) {
    return ColorScheme(
      brightness: brightness,
      primary: NexusPalette.primary,
      onPrimary: NexusPalette.onPrimary,
      secondary: NexusPalette.commerce,
      onSecondary: NexusPalette.onCommerce,
      surface: colors.pageSurface,
      onSurface: colors.headingText,
      surfaceContainer: colors.cardSurface,
      surfaceContainerHigh: colors.elevatedSurface,
      outline: colors.hairline,
      error: NexusPalette.warning,
      onError: NexusPalette.onPrimary,
    );
  }

  static TextTheme _textTheme(NexusColors colors) {
    return const TextTheme(
      displayLarge: NexusType.displayXl,
      displayMedium: NexusType.displayLg,
      displaySmall: NexusType.displayMd,
      headlineLarge: NexusType.headingXl,
      headlineMedium: NexusType.headingLg,
      headlineSmall: NexusType.headingMd,
      titleMedium: NexusType.bodyStrong,
      bodyLarge: NexusType.bodyMd,
      bodyMedium: NexusType.bodySm,
      bodySmall: NexusType.captionMd,
      labelLarge: NexusType.buttonLg,
      labelMedium: NexusType.buttonMd,
      labelSmall: NexusType.captionSm,
    ).apply(
      // Display and heading tiers carry the heading ink; running text carries the body ink.
      displayColor: colors.headingText,
      bodyColor: colors.bodyText,
    );
  }
}
