import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexus_library/src/core/network/api_client.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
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

  setUp(() => api = _FakeAuthApi());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authApiProvider.overrideWithValue(api)],
        child: MaterialApp.router(
          theme: NexusTheme.light(),
          routerConfig: GoRouter(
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
  });
}
