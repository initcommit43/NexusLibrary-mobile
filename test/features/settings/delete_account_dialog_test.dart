import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/settings/data/settings_api.dart';
import 'package:nexus_library/src/features/settings/presentation/widgets/delete_account_dialog.dart';

import 'settings_fakes.dart';

void main() {
  late FakeSettingsApi api;
  late SpyAuthController auth;

  /// Whatever the dialog resolved to, or null while it is still open. The caller stops
  /// showing its screen on a true, so what comes back matters as much as what was sent.
  bool? deleted;

  setUp(() {
    api = FakeSettingsApi();
    auth = SpyAuthController();
    deleted = null;
  });

  /// Opens the dialog the way settings does, from a screen that stays behind it.
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsApiProvider.overrideWithValue(api),
          authControllerProvider.overrideWith(() => auth),
        ],
        child: MaterialApp(
          theme: NexusTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => deleted = await DeleteAccountDialog.show(context),
                child: const Text('Delete account'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
  }

  Future<void> typeAndDelete(WidgetTester tester, String password) async {
    await tester.enterText(find.byType(TextField), password);
    await tester.tap(find.text('Delete everything'));
    await tester.pumpAndSettle();
  }

  testWidgets('says what is lost and asks for the password', (tester) async {
    await open(tester);

    expect(find.text('Delete your account?'), findsOneWidget);
    expect(
      find.text(
        'This deletes your account and everything you have tracked — every shelf, '
        'rating and note. It cannot be undone.',
      ),
      findsOneWidget,
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.obscureText, isTrue);
    expect(field.decoration?.hintText, 'Password');
  });

  testWidgets('an empty password reaches nothing', (tester) async {
    await open(tester);

    await tester.tap(find.text('Delete everything'));
    await tester.pumpAndSettle();

    expect(api.deletionAttempts, isEmpty);
    expect(find.text('Delete your account?'), findsOneWidget);
  });

  testWidgets('the account goes and the session with it', (tester) async {
    await open(tester);

    await typeAndDelete(tester, 'correct-horse');

    expect(api.deletionAttempts.single, 'correct-horse');
    expect(auth.sessionsForgotten, 1);
    expect(find.text('Delete your account?'), findsNothing);
    expect(deleted, isTrue);
  });

  testWidgets('a refusal is shown in the server own words', (tester) async {
    api.refuseWith = const ServerFailure('That password is wrong.', status: 401);
    await open(tester);

    await typeAndDelete(tester, 'wrong');

    expect(find.text('That password is wrong.'), findsOneWidget);
    // Still open, and still signed in: a mistyped password costs the attempt, not the screen.
    expect(find.text('Delete your account?'), findsOneWidget);
    expect(auth.sessionsForgotten, 0);
  });

  testWidgets('a refused attempt can be made again', (tester) async {
    api.refuseWith = const ServerFailure('That password is wrong.', status: 401);
    await open(tester);
    await typeAndDelete(tester, 'wrong');

    api.refuseWith = null;
    await typeAndDelete(tester, 'correct-horse');

    expect(auth.sessionsForgotten, 1);
    expect(deleted, isTrue);
  });

  testWidgets('a tap outside does not take the typed password with it', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'correct-horse');

    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    expect(find.text('Delete your account?'), findsOneWidget);
    expect(deleted, isNull);
  });

  testWidgets('cancelling leaves the account alone', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'correct-horse');

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(api.deletionAttempts, isEmpty);
    expect(auth.sessionsForgotten, 0);
    expect(deleted, isFalse);
  });
}
