import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/inset_field.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/settings/data/settings_api.dart';
import 'package:nexus_library/src/features/settings/presentation/profile_edit_screen.dart';

import 'settings_fakes.dart';

void main() {
  late FakeSettingsApi api;
  late SpyAuthController auth;

  setUp(() {
    api = FakeSettingsApi();
    auth = SpyAuthController();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2000);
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
            initialLocation: '/edit',
            routes: <RouteBase>[
              // Nested so the screen sits on a stack, which is how it is always reached —
              // a bare route would have nothing under it to pop back to.
              GoRoute(
                path: '/',
                builder: (context, state) => const Text('settings'),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) => const ProfileEditScreen(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder fieldAt(int index) => find.byType(InsetField).at(index);

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('starts at what the account already says', (tester) async {
    await pump(tester);

    expect(find.text('reader'), findsOneWidget);
    expect(find.text('reader@example.com'), findsOneWidget);
  });

  testWidgets('sends only the field that changed', (tester) async {
    await pump(tester);

    await tester.enterText(fieldAt(0), 'newname');
    await save(tester);

    // An omitted field is left alone by the server, so sending the untouched address back
    // would ask it to re-check an address nobody edited.
    expect(api.profileUpdates.single.username, 'newname');
    expect(api.profileUpdates.single.email, isNull);
  });

  testWidgets('sends both when both changed', (tester) async {
    await pump(tester);

    await tester.enterText(fieldAt(0), 'newname');
    await tester.enterText(fieldAt(1), 'new@example.com');
    await save(tester);

    expect(api.profileUpdates.single.username, 'newname');
    expect(api.profileUpdates.single.email, 'new@example.com');
  });

  testWidgets('says nothing to the server when neither changed', (tester) async {
    await pump(tester);

    await save(tester);

    expect(api.profileUpdates, isEmpty);
  });

  testWidgets('will not send an emptied box', (tester) async {
    await pump(tester);

    await tester.enterText(fieldAt(0), '');
    await save(tester);

    expect(api.profileUpdates, isEmpty);
  });

  testWidgets('adopts the updated account and leaves the screen', (tester) async {
    await pump(tester);

    await tester.enterText(fieldAt(0), 'newname');
    await save(tester);

    expect(auth.recorded, renamedReader);
    expect(find.text('settings'), findsOneWidget);
  });

  testWidgets('shows what the server said about a field and stays put', (tester) async {
    api.refuseWith = const ServerFailure(
      'Please check the highlighted fields.',
      status: 409,
      fieldErrors: <String, String>{'username': 'is already taken'},
    );
    await pump(tester);

    await tester.enterText(fieldAt(0), 'newname');
    await save(tester);

    expect(find.text('is already taken'), findsOneWidget);
    expect(find.byType(ProfileEditScreen), findsOneWidget);
    expect(auth.recorded, isNull);
  });

  testWidgets('falls back to the message when nothing was said about a field', (tester) async {
    api.refuseWith = const NetworkFailure('NexusLibrary could not be reached.');
    await pump(tester);

    await tester.enterText(fieldAt(1), 'new@example.com');
    await save(tester);

    expect(find.text('NexusLibrary could not be reached.'), findsOneWidget);
  });
}
