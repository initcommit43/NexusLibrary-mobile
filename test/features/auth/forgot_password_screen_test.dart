import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexus_library/src/core/network/api_client.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/primary_button.dart';
import 'package:nexus_library/src/features/auth/application/reset_link_cooldown.dart';
import 'package:nexus_library/src/features/auth/data/auth_api.dart';
import 'package:nexus_library/src/features/auth/presentation/forgot_password_screen.dart';

/// Answers the reset endpoints without a network. Everything it does is silent on purpose,
/// which is the behaviour under test.
class _FakeAuthApi implements AuthApi {
  final List<String> asked = <String>[];
  ApiFailure? refuseWith;

  @override
  Future<void> forgotPassword(String email) async {
    asked.add(email);
    final failure = refuseWith;
    if (failure != null) throw failure;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeAuthApi api;
  late ProviderContainer container;
  late GoRouter router;

  setUp(() => api = _FakeAuthApi());

  Future<void> pump(WidgetTester tester) async {
    container = ProviderContainer(
      overrides: [authApiProvider.overrideWithValue(api)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: NexusTheme.light(),
          routerConfig: router = GoRouter(
            initialLocation: '/forgot',
            routes: <RouteBase>[
              GoRoute(
                path: '/',
                builder: (context, state) => const Text('sign in'),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'forgot',
                    builder: (context, state) => const ForgotPasswordScreen(),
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

  Future<void> ask(WidgetTester tester, String address) async {
    await tester.enterText(find.byType(TextField).first, address);
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();
  }

  testWidgets('trims the address it asks about', (tester) async {
    await pump(tester);

    await ask(tester, '  reader@example.com ');

    expect(api.asked.single, 'reader@example.com');

    await tester.pump(ResetLinkCooldown.window);
  });

  testWidgets('will not ask about nothing', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();

    expect(api.asked, isEmpty);
  });

  testWidgets('never says whether the address had an account', (tester) async {
    await pump(tester);

    await ask(tester, 'nobody@example.com');

    // The same sentence a real address gets. The endpoint answers 204 either way, and so
    // must this.
    expect(find.text('Check your email'), findsOneWidget);
    expect(
      find.textContaining('If that address has an account'),
      findsOneWidget,
    );
    expect(find.byType(TextField), findsNothing);

    await tester.pump(ResetLinkCooldown.window);
  });

  testWidgets('reports a refusal rather than claiming a link was sent', (tester) async {
    api.refuseWith = const NetworkFailure('NexusLibrary could not be reached.');
    await pump(tester);

    await ask(tester, 'reader@example.com');

    expect(find.text('NexusLibrary could not be reached.'), findsOneWidget);
    expect(find.text('Check your email'), findsNothing);
  });

  testWidgets('goes back to sign in from the notice', (tester) async {
    await pump(tester);
    await ask(tester, 'reader@example.com');

    await tester.tap(find.text('Back to sign in'));
    await tester.pumpAndSettle();

    expect(find.text('sign in'), findsOneWidget);

    await tester.pump(ResetLinkCooldown.window);
  });

  testWidgets('will not ask twice for the same address', (tester) async {
    await pump(tester);
    await ask(tester, 'reader@example.com');

    // Left and opened again from scratch, which is what used to clear the hold.
    await tester.tap(find.text('Back to sign in'));
    await tester.pumpAndSettle();
    unawaited(router.push<void>('/forgot'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'reader@example.com');
    await tester.pumpAndSettle();

    expect(
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
      isNull,
    );
    expect(find.textContaining('You can ask for another'), findsOneWidget);
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();
    expect(api.asked, hasLength(1));

    await tester.pump(ResetLinkCooldown.window);
  });

  testWidgets('lets a different address through straight away', (tester) async {
    await pump(tester);
    await ask(tester, 'reader@example.com');
    await tester.tap(find.text('Back to sign in'));
    await tester.pumpAndSettle();
    unawaited(router.push<void>('/forgot'));
    await tester.pumpAndSettle();

    // The cap is per account, so another address is a different question.
    await tester.enterText(find.byType(TextField).first, 'someone@example.com');
    await tester.pumpAndSettle();

    expect(
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
      isNotNull,
    );

    await tester.pump(ResetLinkCooldown.window);
  });

  testWidgets('frees the button once the hold runs out', (tester) async {
    await pump(tester);
    await ask(tester, 'reader@example.com');
    await tester.tap(find.text('Back to sign in'));
    await tester.pumpAndSettle();
    unawaited(router.push<void>('/forgot'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'reader@example.com');
    await tester.pumpAndSettle();

    await tester.pump(ResetLinkCooldown.window);
    await tester.pumpAndSettle();

    expect(
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
      isNotNull,
    );
    expect(find.textContaining('You can ask for another'), findsNothing);
  });

  testWidgets('a failed ask does not hold the button', (tester) async {
    api.refuseWith = const NetworkFailure('NexusLibrary could not be reached.');
    await pump(tester);

    await ask(tester, 'reader@example.com');

    // Nothing was asked for, so nothing is owed a wait.
    expect(
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
      isNotNull,
    );
  });
}
