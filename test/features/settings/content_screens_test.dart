import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/primary_button.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/settings/data/settings_api.dart';
import 'package:nexus_library/src/features/settings/domain/cleared_library.dart';
import 'package:nexus_library/src/features/settings/domain/content_visibility.dart';
import 'package:nexus_library/src/features/settings/presentation/clear_library_screen.dart';
import 'package:nexus_library/src/features/settings/presentation/mature_content_screen.dart';

import 'settings_fakes.dart';

void main() {
  late FakeSettingsApi api;
  late SpyAuthController auth;

  setUp(() {
    api = FakeSettingsApi();
    auth = SpyAuthController();
  });

  Future<void> pump(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsApiProvider.overrideWithValue(api),
          authControllerProvider.overrideWith(() => auth),
        ],
        child: MaterialApp.router(
          theme: NexusTheme.light(),
          routerConfig: GoRouter(
            initialLocation: '/here',
            routes: <RouteBase>[
              GoRoute(
                path: '/',
                builder: (context, state) => const Text('settings'),
                routes: <RouteBase>[
                  GoRoute(path: 'here', builder: (context, state) => screen),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Switch switchFor(WidgetTester tester, String label) => tester.widget<Switch>(
    find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(Row)),
      matching: find.byType(Switch),
    ),
  );

  group('mature content', () {
    testWidgets('leaves the 18+ switch untouchable without a date of birth', (tester) async {
      await pump(tester, const MatureContentScreen());

      // Visible but dead, so there is somewhere to put the reason.
      expect(switchFor(tester, 'Show 18+ titles').onChanged, isNull);
      expect(find.text('Add your date of birth first'), findsOneWidget);
      expect(switchFor(tester, 'Blur their covers').onChanged, isNotNull);
    });

    testWidgets('says which rule is in the way once a date is known', (tester) async {
      api.visibility = const ContentVisibility(
        showAdult: false,
        blurAdult: true,
        adultAllowed: false,
        dateOfBirthSet: true,
      );

      await pump(tester, const MatureContentScreen());

      expect(find.text('18 and over only'), findsOneWidget);
      // Nothing left to add, so the row that would lead there is gone.
      expect(find.text('Add your date of birth'), findsNothing);
    });

    testWidgets('sends only the switch that moved', (tester) async {
      api.visibility = const ContentVisibility(
        showAdult: false,
        blurAdult: true,
        adultAllowed: true,
        dateOfBirthSet: true,
      );
      await pump(tester, const MatureContentScreen());

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();

      expect(api.contentChanges.single, <String, bool>{'showAdult': true});
    });

    testWidgets('says why a change was refused', (tester) async {
      api.visibility = const ContentVisibility(
        showAdult: false,
        blurAdult: true,
        adultAllowed: true,
        dateOfBirthSet: true,
      );
      await pump(tester, const MatureContentScreen());
      api.refuseWith = const ServerFailure('Could not save that setting.', status: 500);

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();

      expect(find.text('Could not save that setting.'), findsOneWidget);
      // Put back where it was, because the server never took it.
      expect(switchFor(tester, 'Show 18+ titles').value, isFalse);
    });
  });

  group('clear library', () {
    bool buttonEnabled(WidgetTester tester) =>
        tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed != null;

    testWidgets('starts with every shelf chosen', (tester) async {
      await pump(tester, const ClearLibraryScreen());

      expect(find.byIcon(CupertinoIcons.checkmark), findsNWidgets(6));
      expect(buttonEnabled(tester), isTrue);
    });

    testWidgets('marks the button as the one that cannot be taken back', (tester) async {
      await pump(tester, const ClearLibraryScreen());

      expect(tester.widget<PrimaryButton>(find.byType(PrimaryButton)).destructive, isTrue);
    });

    testWidgets('will not run with nothing chosen', (tester) async {
      await pump(tester, const ClearLibraryScreen());

      for (final label in <String>['Games', 'Anime', 'Manga', 'Films', 'Shows', 'Books']) {
        await tester.tap(find.text(label));
        await tester.pump();
      }

      expect(buttonEnabled(tester), isFalse);
    });

    testWidgets('asks before it runs, and does nothing when refused', (tester) async {
      await pump(tester, const ClearLibraryScreen());

      await tester.tap(find.text('Clear these shelves'));
      await tester.pumpAndSettle();

      expect(find.text('Permanently delete everything on these shelves?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(api.cleared, isEmpty);
    });

    testWidgets('clears only the shelves left ticked', (tester) async {
      await pump(tester, const ClearLibraryScreen());
      await tester.tap(find.text('Games'));
      await tester.pump();

      await tester.tap(find.text('Clear these shelves'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      expect(api.cleared.single, isNot(contains(MediaType.game)));
      expect(api.cleared.single, contains(MediaType.anime));
    });

    testWidgets('counts what went, in the server’s numbers', (tester) async {
      api.clearedResult = const ClearedLibrary(entries: 1, activity: 2);
      await pump(tester, const ClearLibraryScreen());

      await tester.tap(find.text('Clear these shelves'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      expect(find.text('Cleared 1 entry.'), findsOneWidget);
    });

    testWidgets('says so when there was nothing to clear', (tester) async {
      api.clearedResult = const ClearedLibrary(entries: 0, activity: 0);
      await pump(tester, const ClearLibraryScreen());

      await tester.tap(find.text('Clear these shelves'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      expect(find.text('Nothing to clear on those shelves.'), findsOneWidget);
    });
  });
}
