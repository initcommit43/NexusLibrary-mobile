import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/settings/data/export_sheet.dart';
import 'package:nexus_library/src/features/settings/data/settings_api.dart';
import 'package:nexus_library/src/features/settings/data/theme_store.dart';
import 'package:nexus_library/src/features/settings/domain/module_preferences.dart';
import 'package:nexus_library/src/features/settings/presentation/settings_screen.dart';

import 'settings_fakes.dart';

void main() {
  late FakeSettingsApi api;
  late SpyAuthController auth;
  late FakeThemeStore themes;
  late FakeExportSheet sheet;

  setUp(() {
    api = FakeSettingsApi();
    auth = SpyAuthController();
    themes = FakeThemeStore();
    sheet = FakeExportSheet();
  });

  Future<void> pump(WidgetTester tester) async {
    // Tall enough to hold the whole page, because a row that has scrolled off cannot be
    // tapped, and wider than a phone because the test font draws every glyph as a full square
    // — at a real width these labels would overflow the test's fake font, not the layout.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsApiProvider.overrideWithValue(api),
          themeStoreProvider.overrideWithValue(themes),
          exportSheetProvider.overrideWithValue(sheet),
          authControllerProvider.overrideWith(() => auth),
        ],
        child: MaterialApp(theme: NexusTheme.light(), home: const SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The switch belonging to a named row, rather than whichever one comes first.
  Finder switchFor(String label) => find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(Row)),
    matching: find.byType(Switch),
  );

  testWidgets('holds the four sections v1 offers', (tester) async {
    await pump(tester);

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Modules'), findsOneWidget);
    expect(find.text('Favourites'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
  });

  testWidgets('lists a switch per medium, not per module', (tester) async {
    await pump(tester);

    // Anime and manga are one module and two rows: wanting one without the other is ordinary.
    expect(find.text('Anime'), findsOneWidget);
    expect(find.text('Manga'), findsOneWidget);
    expect(switchFor('Anime'), findsOneWidget);
    expect(switchFor('Manga'), findsOneWidget);
  });

  testWidgets('a medium already off comes up off', (tester) async {
    api.modulePreferences = const ModulePreferences(disabled: <MediaType>[MediaType.book]);
    await pump(tester);

    expect(tester.widget<Switch>(switchFor('Books')).value, isFalse);
    expect(tester.widget<Switch>(switchFor('Anime')).value, isTrue);
  });

  testWidgets('switching a medium off sends the whole disabled set', (tester) async {
    api.modulePreferences = const ModulePreferences(disabled: <MediaType>[MediaType.manga]);
    await pump(tester);

    await tester.tap(switchFor('Books'));
    await tester.pumpAndSettle();

    expect(
      api.moduleReplacements.single,
      containsAll(<MediaType>[MediaType.manga, MediaType.book]),
    );
  });

  testWidgets('dark mode is written down as a choice of its own', (tester) async {
    await pump(tester);

    expect(tester.widget<Switch>(switchFor('Dark mode')).value, isFalse);

    await tester.tap(switchFor('Dark mode'));
    await tester.pumpAndSettle();

    expect(themes.stored, ThemeMode.dark);
  });

  testWidgets('signing out goes through the only thing that holds the session', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(auth.signOuts, 1);
  });

  testWidgets('exporting hands the file to the device own sheet', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Export your data'));
    await tester.pumpAndSettle();

    expect(sheet.fileNames.single, 'nexus-data-2026-09-03.json');
    // An iPad needs somewhere to point the popover, and the row is it.
    expect(sheet.origin, isNotNull);
  });

  testWidgets('a refused export says so and leaves the row usable', (tester) async {
    api.refuseWith = const ServerFailure('Try again later.', status: 503);
    await pump(tester);

    await tester.tap(find.text('Export your data'));
    await tester.pumpAndSettle();

    expect(find.text('Could not export your data'), findsOneWidget);
    expect(find.text('Try again later.'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    api.refuseWith = null;
    await tester.tap(find.text('Export your data'));
    await tester.pumpAndSettle();

    expect(sheet.fileNames, hasLength(1));
  });

  testWidgets('deleting the account asks before it happens', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();

    expect(find.text('Delete your account?'), findsOneWidget);
    expect(api.deletionAttempts, isEmpty);
  });
}
