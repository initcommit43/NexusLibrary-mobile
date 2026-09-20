import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/theme/nexus_palette.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/profile/presentation/widgets/profile_banner_view.dart';
import 'package:nexus_library/src/features/settings/domain/profile_banner.dart';

const String _hint = 'Choose a banner on the web';

Widget _harness(ProfileBanner? banner) => MaterialApp(
  theme: NexusTheme.light(),
  home: Scaffold(body: ProfileBannerView(banner: banner)),
);

/// The band's own fill, which is what shows when there is no image over it.
Color _bandColour(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: find.byType(ProfileBannerView),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  return (box.decoration as BoxDecoration).color!;
}

double _hintOpacity(WidgetTester tester) =>
    tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

void main() {
  group('ProfileBannerView', () {
    testWidgets('falls back to the accent when no banner was chosen', (tester) async {
      await tester.pumpWidget(_harness(null));

      expect(_bandColour(tester), NexusPalette.primary);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('keeps the accent behind a chosen banner, so a failed load lands on it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          const ProfileBanner(
            imageUrl: 'https://example.com/banner.jpg',
            title: 'A tracked title',
            mediaType: MediaType.anime,
            source: Source.anilist,
            externalId: '1',
          ),
        ),
      );

      expect(_bandColour(tester), NexusPalette.primary);
    });

    testWidgets('hides the hint until the band is tapped', (tester) async {
      await tester.pumpWidget(_harness(null));

      expect(_hintOpacity(tester), 0);
      expect(find.text(_hint), findsOneWidget);
    });

    testWidgets('blends the hint in on tap and back out after it lingers', (tester) async {
      await tester.pumpWidget(_harness(null));

      await tester.tap(find.byType(ProfileBannerView));
      await tester.pump();
      expect(_hintOpacity(tester), 1);

      // Still up part way through the linger, gone once it has run out.
      await tester.pump(const Duration(seconds: 2));
      expect(_hintOpacity(tester), 1);

      await tester.pump(const Duration(seconds: 2));
      expect(_hintOpacity(tester), 0);

      await tester.pumpAndSettle();
    });

    testWidgets('a second tap holds the hint rather than cutting it short', (tester) async {
      await tester.pumpWidget(_harness(null));

      await tester.tap(find.byType(ProfileBannerView));
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.byType(ProfileBannerView));
      await tester.pump(const Duration(seconds: 2));
      expect(_hintOpacity(tester), 1);

      await tester.pump(const Duration(seconds: 2));
      expect(_hintOpacity(tester), 0);

      await tester.pumpAndSettle();
    });

    testWidgets('leaves no timer behind when it is disposed mid-hint', (tester) async {
      await tester.pumpWidget(_harness(null));

      await tester.tap(find.byType(ProfileBannerView));
      await tester.pump();

      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
