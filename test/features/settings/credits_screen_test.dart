import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/settings/domain/credit.dart';
import 'package:nexus_library/src/features/settings/presentation/credits_screen.dart';

void main() {
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          theme: NexusTheme.light(),
          routerConfig: GoRouter(
            routes: <RouteBase>[
              GoRoute(path: '/', builder: (context, state) => const CreditsScreen()),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('names every service the catalogue is built from', (tester) async {
    await pump(tester);

    for (final credit in nexusCredits) {
      expect(find.text(credit.name), findsOneWidget, reason: credit.name);
    }
  });

  testWidgets('shows every required attribution word for word', (tester) async {
    await pump(tester);

    // These are contractual. A test that only counted them would pass on a paraphrase.
    for (final credit in nexusCredits) {
      final notice = credit.required;
      if (notice != null) {
        expect(find.text(notice), findsOneWidget, reason: credit.name);
      }
    }
  });

  testWidgets('carries the TMDB notice exactly as their terms word it', (tester) async {
    await pump(tester);

    expect(
      find.text('This product uses the TMDB API but is not endorsed or certified by TMDB.'),
      findsOneWidget,
    );
  });

  testWidgets('credits the typefaces it ships with their licences', (tester) async {
    await pump(tester);

    expect(find.text('Inter'), findsOneWidget);
    expect(find.text('Krub'), findsOneWidget);
    expect(find.textContaining('SIL Open Font License 1.1'), findsWidgets);
  });

  testWidgets('disclaims endorsement', (tester) async {
    await pump(tester);

    expect(find.textContaining('does not imply that the'), findsOneWidget);
  });
}
