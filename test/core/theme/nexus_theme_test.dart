import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/theme/nexus_colors.dart';
import 'package:nexus_library/src/core/theme/nexus_elevation.dart';
import 'package:nexus_library/src/core/theme/nexus_palette.dart';
import 'package:nexus_library/src/core/theme/nexus_spacing.dart';
import 'package:nexus_library/src/core/theme/nexus_type.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';

/// These assertions restate the published design-system values rather than deriving them, so a
/// token edited here without a matching change in the design system fails the build. That drift
/// is the only failure mode a token file really has.
const List<TextStyle> _allTiers = <TextStyle>[
  NexusType.displayXl,
  NexusType.displayLg,
  NexusType.displayMd,
  NexusType.headingXl,
  NexusType.headingLg,
  NexusType.headingMd,
  NexusType.bodyMd,
  NexusType.bodyStrong,
  NexusType.bodySm,
  NexusType.captionMd,
  NexusType.captionSm,
  NexusType.linkMd,
  NexusType.buttonLg,
  NexusType.buttonMd,
];

void main() {
  group('palette', () {
    test('carries the brand and accent values', () {
      expect(NexusPalette.primary, const Color(0xFF0070D1));
      expect(NexusPalette.primaryPressed, const Color(0xFF0064B7));
      expect(NexusPalette.primaryActive, const Color(0xFF004D8D));
      expect(NexusPalette.commerce, const Color(0xFFD53B00));
      expect(NexusPalette.spotlightYellow, const Color(0xFFDEFF20));
    });

    test('keeps fractional alpha rather than a rounded byte', () {
      expect(NexusPalette.bodyLight, const Color.fromRGBO(0, 0, 0, 0.6));
      expect(NexusPalette.bodyDark, const Color.fromRGBO(255, 255, 255, 0.7));
      expect(NexusPalette.muteDark, const Color.fromRGBO(229, 229, 229, 0.55));
      expect(NexusPalette.hairlineDark, const Color.fromRGBO(229, 229, 229, 0.2));
    });

    test('defines exactly the two permitted gradients', () {
      expect(NexusPalette.premiumGold.colors, <Color>[
        NexusPalette.premiumGoldStart,
        NexusPalette.premiumGoldMid,
        NexusPalette.premiumGoldEnd,
      ]);
      expect(NexusPalette.milestone.colors.last, NexusPalette.canvasDark);
    });
  });

  group('scale', () {
    test('spacing steps stay on the 4/8pt grid iOS lays out on', () {
      expect(
        <double>[
          NexusSpacing.xxs,
          NexusSpacing.xs,
          NexusSpacing.sm,
          NexusSpacing.md,
          NexusSpacing.lg,
          NexusSpacing.xl,
          NexusSpacing.xxl,
        ],
        <double>[4, 8, 12, 16, 24, 32, 48],
      );
      for (final step in <double>[
        NexusSpacing.xs,
        NexusSpacing.md,
        NexusSpacing.lg,
        NexusSpacing.xl,
        NexusSpacing.xxl,
        NexusSpacing.section,
        NexusSpacing.screenMargin,
      ]) {
        expect(step % 8, 0, reason: '$step is off the 8pt grid');
      }
    });

    test('the desktop-only measurements are replaced by iOS ones', () {
      expect(NexusSpacing.section, 48);
      expect(NexusSpacing.screenMargin, 16);
      expect(NexusSpacing.minimumTapTarget, 44);
    });

    test('radii match the published scale', () {
      expect(
        <double>[NexusRadius.none, NexusRadius.sm, NexusRadius.md, NexusRadius.lg],
        <double>[0, 4, 8, 16],
      );
    });

    test('the tier sizes are the iOS ladder, not the desktop one', () {
      expect(NexusType.displayXl.fontSize, 34);
      expect(NexusType.displayLg.fontSize, 28);
      expect(NexusType.displayMd.fontSize, 22);
      expect(NexusType.headingXl.fontSize, 20);
      expect(NexusType.bodyMd.fontSize, 17);
      expect(NexusType.bodySm.fontSize, 15);
      expect(NexusType.captionMd.fontSize, 13);
      expect(NexusType.captionSm.fontSize, 11);
    });

    test('every tier sits on a size Apple actually defines', () {
      final iosSizes = <double>{34, 28, 22, 20, 17, 16, 15, 13, 12, 11};
      for (final style in _allTiers) {
        expect(
          iosSizes,
          contains(style.fontSize),
          reason: '${style.fontSize} is not an iOS text size',
        );
      }
    });

    test('weights and line-height ratios stay as the design system set them', () {
      expect(NexusType.displayXl.fontWeight, FontWeight.w300);
      expect(NexusType.displayXl.letterSpacing, -0.1);
      expect(NexusType.headingLg.fontWeight, FontWeight.w300);
      expect(NexusType.bodyMd.height, 1.5);
      expect(NexusType.buttonMd.letterSpacing, 0.324);
      expect(NexusType.buttonLg.fontWeight, FontWeight.w700);
    });

    test('the two tiers sharing Headline stay apart by weight', () {
      expect(NexusType.headingLg.fontSize, NexusType.headingMd.fontSize);
      expect(NexusType.headingLg.fontWeight, isNot(NexusType.headingMd.fontWeight));
    });

    test('every tier asks for the bundled face', () {
      for (final style in _allTiers) {
        expect(style.fontFamily, 'Inter');
      }
    });

    test('a card rests flat and only lifts under press', () {
      expect(NexusElevation.none, isEmpty);
      expect(NexusElevation.press.single.blurRadius, 12);
      expect(NexusElevation.press.single.offset, const Offset(0, 4));
    });
  });

  group('theme', () {
    test('each brightness takes its own surfaces and text inks', () {
      final light = NexusTheme.light();
      final dark = NexusTheme.dark();

      // The page is grounded in the cooler surface and cards are raised off it with the
      // lighter one, which is the arrangement the design uses.
      expect(light.scaffoldBackgroundColor, NexusPalette.surfaceCard);
      expect(dark.scaffoldBackgroundColor, NexusPalette.canvasDark);
      expect(light.extension<NexusColors>()!.headingText, NexusPalette.ink);
      expect(dark.extension<NexusColors>()!.headingText, NexusPalette.onDark);
      expect(light.extension<NexusColors>()!.link, NexusPalette.linkLight);
      expect(dark.extension<NexusColors>()!.link, NexusPalette.linkDark);
    });

    test('the sole semantic colour lands on the error role', () {
      expect(NexusTheme.light().colorScheme.error, NexusPalette.warning);
      expect(NexusTheme.dark().colorScheme.error, NexusPalette.warning);
    });

    testWidgets('the extension resolves from a widget below the theme', (tester) async {
      late NexusColors resolved;
      await tester.pumpWidget(
        MaterialApp(
          theme: NexusTheme.light(),
          home: Builder(
            builder: (context) {
              resolved = NexusColors.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolved.cardSurface, NexusPalette.canvasLight);
      expect(resolved.metaText, NexusPalette.muteLight);
    });
  });
}
