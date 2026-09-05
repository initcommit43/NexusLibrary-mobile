import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/auth/domain/auth_user.dart';
import 'package:nexus_library/src/features/auth/presentation/register_screen.dart';
import 'package:nexus_library/src/features/auth/presentation/sign_in_screen.dart';

/// Records what a screen asked for without going near the network.
class _FakeAuthController extends AuthController {
  final List<Map<String, String>> signIns = <Map<String, String>>[];
  final List<Map<String, String>> registrations = <Map<String, String>>[];

  @override
  Future<AuthUser?> build() async => null;

  @override
  Future<void> signIn({required String email, required String password}) async {
    signIns.add(<String, String>{'email': email, 'password': password});
  }

  @override
  Future<void> register({
    required String email,
    required String username,
    required String password,
  }) async {
    registrations.add(<String, String>{
      'email': email,
      'username': username,
      'password': password,
    });
  }

  void fail(Object error) => state = AsyncError<AuthUser?>(error, StackTrace.empty);
}

void main() {
  late _FakeAuthController auth;

  Future<void> pump(WidgetTester tester, Widget screen) async {
    auth = _FakeAuthController();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authControllerProvider.overrideWith(() => auth)],
        child: MaterialApp(theme: NexusTheme.light(), home: screen),
      ),
    );
    await tester.pump();
  }

  group('sign in', () {
    testWidgets('asks for an address and a password', (tester) async {
      await pump(tester, const SignInScreen());

      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Create an account'), findsOneWidget);
    });

    testWidgets('sends what was typed, with the address trimmed', (tester) async {
      await pump(tester, const SignInScreen());

      await tester.enterText(find.byType(TextField).first, '  reader@example.com ');
      await tester.enterText(find.byType(TextField).last, 'hunter2');
      await tester.tap(find.text('Sign in'));
      await tester.pump();

      expect(auth.signIns, <Map<String, String>>[
        <String, String>{'email': 'reader@example.com', 'password': 'hunter2'},
      ]);
    });

    testWidgets('does nothing at all on an empty form', (tester) async {
      await pump(tester, const SignInScreen());

      await tester.tap(find.text('Sign in'));
      await tester.pump();

      expect(auth.signIns, isEmpty);
    });

    testWidgets('shows a refusal in the words the server used', (tester) async {
      await pump(tester, const SignInScreen());

      auth.fail(const ServerFailure('Those details do not match.', status: 401));
      await tester.pump();

      expect(find.text('Those details do not match.'), findsOneWidget);
    });

    testWidgets('says something useful when the server was never reached', (tester) async {
      await pump(tester, const SignInScreen());

      auth.fail(const NetworkFailure('No connection.'));
      await tester.pump();

      expect(find.text('No connection.'), findsOneWidget);
    });

    testWidgets('prefers field errors where the server gave them', (tester) async {
      await pump(tester, const SignInScreen());

      auth.fail(const ServerFailure(
        'Validation failed.',
        status: 400,
        fieldErrors: <String, String>{'email': 'Not an address.'},
      ));
      await tester.pump();

      expect(find.text('Not an address.'), findsOneWidget);
      expect(find.text('Validation failed.'), findsNothing);
    });
  });

  group('register', () {
    testWidgets('asks for a username as well', (tester) async {
      await pump(tester, const RegisterScreen());

      expect(find.byType(TextField), findsNWidgets(3));
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);
    });

    testWidgets('sends all three fields', (tester) async {
      await pump(tester, const RegisterScreen());

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'reader@example.com');
      await tester.enterText(fields.at(1), 'reader');
      await tester.enterText(fields.at(2), 'hunter2');
      await tester.tap(find.text('Create account'));
      await tester.pump();

      expect(auth.registrations.single, <String, String>{
        'email': 'reader@example.com',
        'username': 'reader',
        'password': 'hunter2',
      });
    });

    testWidgets('will not submit until every field has something in it', (tester) async {
      await pump(tester, const RegisterScreen());

      await tester.enterText(find.byType(TextField).at(0), 'reader@example.com');
      await tester.tap(find.text('Create account'));
      await tester.pump();

      expect(auth.registrations, isEmpty);
    });
  });
}
