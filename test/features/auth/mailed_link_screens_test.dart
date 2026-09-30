import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexus_library/src/core/network/api_client.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/auth/data/auth_api.dart';
import 'package:nexus_library/src/features/auth/presentation/reset_password_screen.dart';
import 'package:nexus_library/src/features/auth/presentation/verify_email_screen.dart';
import 'package:nexus_library/src/routing/app_routes.dart';

class _FakeAuthApi implements AuthApi {
  final List<({String token, String password})> resets = <({String token, String password})>[];
  final List<String> verified = <String>[];
  ApiFailure? refuseWith;

  /// Held open so a test can look at the screen while the call is still in flight.
  Completer<void>? pending;

  @override
  Future<void> resetPassword({required String token, required String password}) async {
    resets.add((token: token, password: password));
    final failure = refuseWith;
    if (failure != null) throw failure;
  }

  @override
  Future<void> verifyEmail(String token) async {
    verified.add(token);
    await pending?.future;
    final failure = refuseWith;
    if (failure != null) throw failure;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeAuthApi api;

  setUp(() => api = _FakeAuthApi());

  Future<void> pump(WidgetTester tester, String location) async {
    final container = ProviderContainer(overrides: [authApiProvider.overrideWithValue(api)]);
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: NexusTheme.light(),
          routerConfig: GoRouter(
            initialLocation: location,
            routes: <RouteBase>[
              GoRoute(
                path: AppRoute.signIn.path,
                builder: (context, state) => const Text('sign in'),
              ),
              GoRoute(
                path: AppRoute.forgotPassword.path,
                builder: (context, state) => const Text('forgot'),
              ),
              GoRoute(
                path: AppRoute.resetPassword.path,
                builder: (context, state) =>
                    ResetPasswordScreen(token: state.uri.queryParameters['token']),
              ),
              GoRoute(
                path: AppRoute.verifyEmail.path,
                builder: (context, state) =>
                    VerifyEmailScreen(token: state.uri.queryParameters['token']),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('reset password', () {
    Future<void> fill(WidgetTester tester, String password, String repeat) async {
      await tester.enterText(find.byType(TextField).at(0), password);
      await tester.enterText(find.byType(TextField).at(1), repeat);
      await tester.ensureVisible(find.text('Set password'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Set password'));
      await tester.pumpAndSettle();
    }

    testWidgets('spends the token from the link on the new password', (tester) async {
      await pump(tester, '/reset-password?token=mailed-token');

      await fill(tester, 'correct-horse-battery', 'correct-horse-battery');

      expect(api.resets.single, (token: 'mailed-token', password: 'correct-horse-battery'));
      expect(find.text('Password changed'), findsOneWidget);
    });

    testWidgets('catches a mistyped repeat before sending anything', (tester) async {
      await pump(tester, '/reset-password?token=mailed-token');

      await fill(tester, 'correct-horse-battery', 'correct-horse-batery');

      expect(api.resets, isEmpty);
      expect(find.text('Those passwords do not match.'), findsOneWidget);
    });

    testWidgets("shows the server's refusal and keeps the form", (tester) async {
      api.refuseWith = const ServerFailure('That link has expired.', status: 400);
      await pump(tester, '/reset-password?token=spent');

      await fill(tester, 'correct-horse-battery', 'correct-horse-battery');

      expect(find.text('That link has expired.'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
    });

    testWidgets('offers a new link instead of a form when the token is missing', (tester) async {
      await pump(tester, '/reset-password');

      expect(find.text('That link is incomplete'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      await tester.tap(find.text('Ask for a new link'));
      await tester.pumpAndSettle();
      expect(find.text('forgot'), findsOneWidget);
    });

    testWidgets('signs in from the confirmation', (tester) async {
      await pump(tester, '/reset-password?token=mailed-token');
      await fill(tester, 'correct-horse-battery', 'correct-horse-battery');

      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('sign in'), findsOneWidget);
    });
  });

  group('verify email', () {
    testWidgets('spends the token once, as the screen opens', (tester) async {
      api.pending = Completer<void>();
      await pump(tester, '/verify-email?token=mailed-token');

      expect(find.text('Confirming your email'), findsOneWidget);

      api.pending!.complete();
      await tester.pumpAndSettle();

      expect(api.verified, <String>['mailed-token']);
      expect(find.text('Email confirmed'), findsOneWidget);
    });

    testWidgets('reads a 410 as a dead link', (tester) async {
      api.refuseWith = const ServerFailure('That link has expired.', status: 410);
      await pump(tester, '/verify-email?token=spent');
      await tester.pumpAndSettle();

      expect(find.text('That link has expired'), findsOneWidget);
    });

    testWidgets('reads anything else as worth trying again', (tester) async {
      api.refuseWith = const NetworkFailure('NexusLibrary could not be reached.');
      await pump(tester, '/verify-email?token=mailed-token');
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong'), findsOneWidget);
    });

    testWidgets('sends nothing for a link with no token', (tester) async {
      await pump(tester, '/verify-email');
      await tester.pumpAndSettle();

      expect(api.verified, isEmpty);
      expect(find.text('That link has expired'), findsOneWidget);
    });
  });
}
