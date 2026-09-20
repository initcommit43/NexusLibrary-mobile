import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/inset_field.dart';
import 'package:nexus_library/src/core/ui/primary_button.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/settings/data/settings_api.dart';
import 'package:nexus_library/src/features/settings/presentation/password_edit_screen.dart';

import 'settings_fakes.dart';

/// Long enough to clear the server's minimum, so a test about something else is not really
/// a test about length.
const String _longEnough = 'correct-horse-battery';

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
            initialLocation: '/password',
            routes: <RouteBase>[
              GoRoute(
                path: '/',
                builder: (context, state) => const Text('settings'),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'password',
                    builder: (context, state) => const PasswordEditScreen(),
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

  bool buttonEnabled(WidgetTester tester) =>
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed != null;

  Future<void> fill(
    WidgetTester tester, {
    required String current,
    required String next,
  }) async {
    await tester.enterText(fieldAt(0), current);
    await tester.enterText(fieldAt(1), next);
    await tester.pumpAndSettle();
  }

  testWidgets('will not send until both boxes are filled', (tester) async {
    await pump(tester);

    expect(buttonEnabled(tester), isFalse);

    await fill(tester, current: 'old-password', next: _longEnough);
    expect(buttonEnabled(tester), isTrue);
  });

  testWidgets('will not send a new password under the minimum', (tester) async {
    await pump(tester);

    await fill(tester, current: 'old-password', next: 'short');

    expect(buttonEnabled(tester), isFalse);
  });

  testWidgets('will not send without the current password', (tester) async {
    await pump(tester);

    await fill(tester, current: '', next: _longEnough);

    expect(buttonEnabled(tester), isFalse);
  });

  testWidgets('sends both passwords and adopts the session that comes back', (tester) async {
    await pump(tester);

    await fill(tester, current: 'old-password', next: _longEnough);
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();

    // Changing a password ends every other session, so the server issues a replacement and
    // staying signed in here depends on adopting it.
    expect(auth.adopted, rotatedSession);
    expect(find.text('settings'), findsOneWidget);
  });

  testWidgets('shows a refused current password and stays put', (tester) async {
    api.refuseWith = const ServerFailure(
      'That password is not right.',
      status: 401,
    );
    await pump(tester);

    await fill(tester, current: 'wrong', next: _longEnough);
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();

    expect(find.text('That password is not right.'), findsOneWidget);
    expect(find.byType(PasswordEditScreen), findsOneWidget);
    expect(auth.adopted, isNull);
  });

  testWidgets('prefers what the server said about a field', (tester) async {
    api.refuseWith = const ServerFailure(
      'Please check the highlighted fields.',
      status: 400,
      fieldErrors: <String, String>{'newPassword': 'is too easy to guess'},
    );
    await pump(tester);

    await fill(tester, current: 'old-password', next: _longEnough);
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();

    expect(find.text('is too easy to guess'), findsOneWidget);
  });
}
