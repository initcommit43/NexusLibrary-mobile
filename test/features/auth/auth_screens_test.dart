import 'package:flutter/cupertino.dart' show CupertinoDatePicker, CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/auth/domain/agreement.dart';
import 'package:nexus_library/src/features/auth/domain/auth_refusals.dart';
import 'package:nexus_library/src/features/auth/domain/auth_user.dart';
import 'package:nexus_library/src/features/auth/presentation/register_screen.dart';
import 'package:nexus_library/src/features/auth/presentation/sign_in_screen.dart';
import 'package:nexus_library/src/core/ui/primary_button.dart';
import 'package:nexus_library/src/features/auth/presentation/widgets/auth_page.dart';

/// Records what a screen asked for without going near the network.
class _FakeAuthController extends AuthController {
  final List<Map<String, String>> signIns = <Map<String, String>>[];
  final List<Map<String, Object>> registrations = <Map<String, Object>>[];

  @override
  Future<AuthUser?> build() async => null;

  /// Set to make the next call refuse, exactly as the real controller does: the failure goes
  /// into state so the screen's inline message still works, and the outcome is read off it.
  ApiFailure? signInFailure;
  ApiFailure? registerFailure;

  final List<String> resends = <String>[];

  @override
  Future<void> signIn({required String login, required String password}) async {
    signIns.add(<String, String>{'login': login, 'password': password});
    final failure = signInFailure;
    if (failure != null) {
      state = AsyncError<AuthUser?>(failure, StackTrace.empty);
    }
  }

  @override
  Future<void> resendVerification(String email) async => resends.add(email);

  @override
  Future<RegistrationOutcome> register({
    required String email,
    required String username,
    required String password,
    required DateTime dateOfBirth,
    required List<AcceptedAgreement> acceptedAgreements,
  }) async {
    registrations.add(<String, Object>{
      'email': email,
      'username': username,
      'password': password,
      'dateOfBirth': dateOfBirth,
      'acceptedAgreements': acceptedAgreements,
    });
    final failure = registerFailure;
    if (failure != null) {
      state = AsyncError<AuthUser?>(failure, StackTrace.empty);
      return RegistrationOutcome.of(failure);
    }
    return RegistrationOutcome.awaitingVerification;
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

  /// Opens the wheel and turns it to [date]. The picker's own callback stands in for the scroll,
  /// which is the one part of this that belongs to Flutter rather than to the screen.
  Future<void> pickDate(WidgetTester tester, DateTime date) async {
    await tester.tap(find.text('Date of birth'));
    await tester.pumpAndSettle();
    tester.widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker)).onDateTimeChanged(date);
    // Dismissed the only way the sheet offers: a tap on the page above it.
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
  }

  Future<void> submitRegistration(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pump();
  }

  group('sign in', () {
    testWidgets('asks for a username or email and a password', (tester) async {
      await pump(tester, const SignInScreen());

      expect(find.text('Username or email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Create an account'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);
    });

    testWidgets('sends what was typed, with the login trimmed', (tester) async {
      await pump(tester, const SignInScreen());

      await tester.enterText(find.byType(TextField).first, '  reader@example.com ');
      await tester.enterText(find.byType(TextField).last, 'hunter2');
      await tester.tap(find.text('Sign in'));
      await tester.pump();

      expect(auth.signIns, <Map<String, String>>[
        <String, String>{'login': 'reader@example.com', 'password': 'hunter2'},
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

    testWidgets('hides the password until it is asked to show it', (tester) async {
      await pump(tester, const SignInScreen());

      TextField passwordField() =>
          tester.widget<TextField>(find.byType(TextField).last);

      expect(passwordField().obscureText, isTrue);
      // Only the password carries the control; there is nothing to reveal in an address.
      expect(find.byIcon(CupertinoIcons.eye), findsOneWidget);

      await tester.tap(find.byIcon(CupertinoIcons.eye));
      await tester.pump();

      expect(passwordField().obscureText, isFalse);
      expect(find.byIcon(CupertinoIcons.eye_slash), findsOneWidget);

      await tester.tap(find.byIcon(CupertinoIcons.eye_slash));
      await tester.pump();

      expect(passwordField().obscureText, isTrue);
    });

    testWidgets('prefers field errors where the server gave them', (tester) async {
      await pump(tester, const SignInScreen());

      auth.fail(const ServerFailure(
        'Validation failed.',
        status: 400,
        fieldErrors: <String, String>{'login': 'Must not be blank.'},
      ));
      await tester.pump();

      expect(find.text('Must not be blank.'), findsOneWidget);
      expect(find.text('Validation failed.'), findsNothing);
    });
  });

  group('register', () {
    testWidgets('asks for a username, a date of birth and the password twice', (tester) async {
      await pump(tester, const RegisterScreen());

      expect(find.byType(TextField), findsNWidgets(4));
      expect(find.text('Date of birth'), findsOneWidget);
      // Both password boxes can be looked at; a typo in either costs an account.
      expect(find.byIcon(CupertinoIcons.eye), findsNWidgets(2));
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Confirm password'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);
    });

    testWidgets('sends the account once both passwords agree', (tester) async {
      await pump(tester, const RegisterScreen());

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'reader@example.com');
      await tester.enterText(fields.at(1), 'reader');
      await pickDate(tester, DateTime(2000, 9, 14));
      await tester.enterText(fields.at(2), 'hunter2');
      await tester.enterText(fields.at(3), 'hunter2');
      await submitRegistration(tester);

      // The confirmation is a check on the typing, not a field the server is told about.
      // Agreements go empty until this form draws the consent block, which the server reads
      // as a legacy client and answers by leaving the EULA outstanding rather than refusing.
      expect(auth.registrations.single, <String, Object>{
        'email': 'reader@example.com',
        'username': 'reader',
        'password': 'hunter2',
        'dateOfBirth': DateTime(2000, 9, 14),
        'acceptedAgreements': const <AcceptedAgreement>[],
      });
    });

    testWidgets('leaves the date empty until one is picked', (tester) async {
      await pump(tester, const RegisterScreen());

      // No pill and no default: a prefilled date could be sent without ever being looked at.
      expect(find.textContaining(RegExp(r'\d{4}$')), findsNothing);

      await pickDate(tester, DateTime(2000, 9, 4));

      expect(find.text('Date of birth'), findsOneWidget);
      expect(find.text('Sep 4, 2000'), findsOneWidget);
    });

    testWidgets('will not submit without a date of birth', (tester) async {
      await pump(tester, const RegisterScreen());

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'reader@example.com');
      await tester.enterText(fields.at(1), 'reader');
      await tester.enterText(fields.at(2), 'hunter2');
      await tester.enterText(fields.at(3), 'hunter2');
      await submitRegistration(tester);

      expect(auth.registrations, isEmpty);
    });

    testWidgets('keeps the date row the height of the fields around it', (tester) async {
      await pump(tester, const RegisterScreen());

      final fieldHeight = tester.getSize(find.byType(TextField).first).height;
      expect(tester.getSize(find.byType(AuthDateField)).height, fieldHeight);

      await pickDate(tester, DateTime(2000, 9, 14));

      expect(tester.getSize(find.byType(AuthDateField)).height, fieldHeight);
    });

    testWidgets('will not send two passwords that disagree', (tester) async {
      await pump(tester, const RegisterScreen());

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'reader@example.com');
      await tester.enterText(fields.at(1), 'reader');
      await pickDate(tester, DateTime(2000, 9, 14));
      await tester.enterText(fields.at(2), 'hunter2');
      await tester.enterText(fields.at(3), 'hunter3');
      await submitRegistration(tester);

      expect(auth.registrations, isEmpty);
      expect(find.text('Those passwords do not match.'), findsOneWidget);
    });

    testWidgets('clears the mismatch once the two agree', (tester) async {
      await pump(tester, const RegisterScreen());

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'reader@example.com');
      await tester.enterText(fields.at(1), 'reader');
      await pickDate(tester, DateTime(2000, 9, 14));
      await tester.enterText(fields.at(2), 'hunter2');
      await tester.enterText(fields.at(3), 'hunter3');
      await submitRegistration(tester);

      await tester.enterText(fields.at(3), 'hunter2');
      await submitRegistration(tester);

      expect(find.text('Those passwords do not match.'), findsNothing);
      expect(auth.registrations, hasLength(1));
    });

    testWidgets('will not submit until every field has something in it', (tester) async {
      await pump(tester, const RegisterScreen());

      await tester.enterText(find.byType(TextField).at(0), 'reader@example.com');
      await submitRegistration(tester);

      expect(auth.registrations, isEmpty);
    });
  });

  group('register outcomes', () {
    Future<void> fillAndSubmit(WidgetTester tester) async {
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'reader@example.com');
      await tester.enterText(fields.at(1), 'reader');
      await pickDate(tester, DateTime(2000, 9, 14));
      await tester.enterText(fields.at(2), 'hunter2');
      await tester.enterText(fields.at(3), 'hunter2');
      await submitRegistration(tester);
      await tester.pumpAndSettle();
    }

    testWidgets('a 202 names the inbox the link went to', (tester) async {
      await pump(tester, const RegisterScreen());

      await fillAndSubmit(tester);

      expect(find.text('Check your email'), findsOneWidget);
      expect(find.textContaining('reader@example.com'), findsOneWidget);
      expect(find.text('Go to sign in'), findsOneWidget);
      // No form left: registering opens no session, and there is nothing here to correct.
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('registration being closed is not shown as a bad form', (tester) async {
      await pump(tester, const RegisterScreen());
      auth.registerFailure = const ServerFailure(
        'This app is not taking new accounts.',
        status: 403,
      );

      await fillAndSubmit(tester);

      expect(find.text('Sign-up is closed'), findsOneWidget);
      expect(find.text('This app is not taking new accounts.'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('a deployment with no mailer says so', (tester) async {
      await pump(tester, const RegisterScreen());
      auth.registerFailure = const ServerFailure(
        'Email verification is not available on this deployment.',
        status: 501,
      );

      await fillAndSubmit(tester);

      expect(find.text('Sign-up is unavailable'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('a correctable refusal keeps the form and its message', (tester) async {
      await pump(tester, const RegisterScreen());
      auth.registerFailure = const ServerFailure(
        'Please check the highlighted fields.',
        status: 400,
        fieldErrors: <String, String>{'username': 'is already taken'},
      );

      await fillAndSubmit(tester);

      expect(find.byType(TextField), findsWidgets);
      expect(find.text('is already taken'), findsOneWidget);
    });
  });

  group('sign in — unconfirmed address', () {
    const ApiFailure unverified = ServerFailure(
      'Confirm your email first.',
      status: 403,
      fieldErrors: <String, String>{'email': 'unverified'},
    );

    Future<void> signInAs(WidgetTester tester, String login) async {
      await tester.enterText(find.byType(TextField).first, login);
      await tester.enterText(find.byType(TextField).last, 'hunter2');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
    }

    testWidgets('replaces the form with the inbox to open', (tester) async {
      await pump(tester, const SignInScreen());
      auth.signInFailure = unverified;

      await signInAs(tester, 'reader@example.com');

      expect(find.text('Confirm your email first'), findsOneWidget);
      expect(find.textContaining('reader@example.com'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('sends another link to that address', (tester) async {
      await pump(tester, const SignInScreen());
      auth.signInFailure = unverified;
      await signInAs(tester, 'reader@example.com');

      await tester.tap(find.text('Send it again'));
      await tester.pumpAndSettle();

      expect(auth.resends, <String>['reader@example.com']);
      // Says nothing about whether one was really sent, and cannot be asked twice.
      expect(find.text('Another link is on its way.'), findsOneWidget);
      expect(
        tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
        isNull,
      );
    });

    testWidgets('has nothing to resend to when signed in by username', (tester) async {
      await pump(tester, const SignInScreen());
      auth.signInFailure = unverified;

      await signInAs(tester, 'reader');

      expect(find.textContaining('your email address'), findsOneWidget);
      expect(
        tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
        isNull,
      );
    });

    testWidgets('goes back to the form', (tester) async {
      await pump(tester, const SignInScreen());
      auth.signInFailure = unverified;
      await signInAs(tester, 'reader@example.com');

      await tester.tap(find.text('Back to sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Username or email'), findsOneWidget);
    });
  });
}
