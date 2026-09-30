import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/app.dart';
import 'package:nexus_library/src/core/ui/nexus_tab_bar.dart';
import 'package:nexus_library/src/core/network/api_client.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/auth/application/outstanding_agreements.dart';
import 'package:nexus_library/src/features/auth/data/agreements_api.dart';
import 'package:nexus_library/src/features/auth/domain/agreement.dart';
import 'package:nexus_library/src/features/auth/presentation/outstanding_agreements_screen.dart';
import 'package:nexus_library/src/features/auth/domain/auth_user.dart';
import 'package:nexus_library/src/features/auth/presentation/register_screen.dart';
import 'package:nexus_library/src/features/auth/presentation/reset_password_screen.dart';
import 'package:nexus_library/src/features/auth/presentation/sign_in_screen.dart';
import 'package:nexus_library/src/features/browse/presentation/browse_screen.dart';
import 'package:nexus_library/src/features/search/presentation/search_screen.dart';
import 'package:nexus_library/src/features/home/presentation/home_screen.dart';
import 'package:nexus_library/src/features/profile/presentation/profile_screen.dart';
import 'package:nexus_library/src/routing/splash_screen.dart';
import 'package:nexus_library/src/routing/app_router.dart';
import 'package:nexus_library/src/routing/app_routes.dart';

const AuthUser _reader = AuthUser(id: 1, email: 'reader@example.com', username: 'reader');

/// Stands in for the real controller so a test can hold the launch-time restore open and
/// settle it on demand. The redirect reacts to nothing else.
class _FakeAuthController extends AuthController {
  final Completer<AuthUser?> _restore = Completer<AuthUser?>();

  @override
  Future<AuthUser?> build() => _restore.future;

  void settleRestore(AuthUser? user) => _restore.complete(user);

  void emit(AsyncValue<AuthUser?> value) => state = value;
}

/// Keeps the settings and legal reads off the network. The gate itself is fed by the session,
/// not by this.
class _StubAgreementsApi implements AgreementsApi {
  @override
  Future<List<AgreementDocument>> current() async => const <AgreementDocument>[];
  @override
  Future<AgreementText> text(Agreement document) async => AgreementText(
    document: document,
    version: '2026-09-20',
    title: document.label,
    updated: '20 September 2026',
    markdown: '## A heading\n\nSome words.',
  );

  @override
  Future<List<AgreementDocument>> outstanding() async => const <AgreementDocument>[];

  @override
  Future<void> accept(List<AcceptedAgreement> agreements) async {}
}

void main() {
  late _FakeAuthController auth;
  late ProviderContainer container;

  /// Everything is built here rather than in `setUp`, which runs outside the fake-async zone
  /// a widget test pumps in: a completer created there never completes while frames run.
  Future<void> launch(WidgetTester tester, {AgreementsApi? agreements}) async {
    auth = _FakeAuthController();
    container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(() => auth),
        agreementsApiProvider.overrideWithValue(agreements ?? _StubAgreementsApi()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const NexusLibraryApp()),
    );
  }

  testWidgets('holds the splash until the stored token has been tried', (tester) async {
    await launch(tester);

    expect(find.byType(SplashScreen), findsOneWidget);
  });

  testWidgets('sends a launch with no session to sign in', (tester) async {
    await launch(tester);

    auth.settleRestore(null);
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('sends a restored session to home', (tester) async {
    await launch(tester);

    auth.settleRestore(_reader);
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('leaves register reachable while signed out', (tester) async {
    await launch(tester);
    auth.settleRestore(null);
    await tester.pumpAndSettle();

    container.read(appRouterProvider).go(AppRoute.register.path);
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsOneWidget);
  });

  testWidgets('opens a mailed reset link while signed out, token and all', (tester) async {
    await launch(tester);
    auth.settleRestore(null);
    await tester.pumpAndSettle();

    container.read(appRouterProvider).go('${AppRoute.resetPassword.path}?token=mailed-token');
    await tester.pumpAndSettle();

    expect(
      tester.widget<ResetPasswordScreen>(find.byType(ResetPasswordScreen)).token,
      'mailed-token',
    );
  });

  testWidgets('keeps a link that launched the app through the splash', (tester) async {
    await launch(tester);

    // Arrives while the stored token is still being tried, as a universal link on a cold
    // start does.
    container.read(appRouterProvider).go('${AppRoute.resetPassword.path}?token=mailed-token');
    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget);

    auth.settleRestore(null);
    await tester.pumpAndSettle();

    expect(
      tester.widget<ResetPasswordScreen>(find.byType(ResetPasswordScreen)).token,
      'mailed-token',
    );
  });

  testWidgets('still holds a kept link to the session rules', (tester) async {
    await launch(tester);

    container.read(appRouterProvider).go('${AppRoute.resetPassword.path}?token=mailed-token');
    await tester.pump();
    auth.settleRestore(_reader);
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('ignores a held location that leads out of the app', (tester) async {
    await launch(tester);

    container.read(appRouterProvider).go('/splash?from=//elsewhere.example.com/x');
    await tester.pump();
    auth.settleRestore(null);
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('does not flash the splash while a sign-in is in flight', (tester) async {
    await launch(tester);
    auth.settleRestore(null);
    await tester.pumpAndSettle();

    auth.emit(const AsyncLoading<AuthUser?>());
    // Not pumpAndSettle: the submit button spins for as long as the sign-in is in flight,
    // so there is no frame at which the tree goes quiet.
    await tester.pump();

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets('opens home once a sign-in succeeds', (tester) async {
    await launch(tester);
    auth.settleRestore(null);
    await tester.pumpAndSettle();

    auth.emit(const AsyncData<AuthUser?>(_reader));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('returns to sign in when the session ends', (tester) async {
    await launch(tester);
    auth.settleRestore(_reader);
    await tester.pumpAndSettle();

    auth.emit(const AsyncData<AuthUser?>(null));
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
  });

  group('the tab bar', () {
    /// Looked for inside the bar only: a destination titles itself with its tab's word, so the
    /// text alone stops being unique once that tab has been opened.
    Future<void> tap(WidgetTester tester, String label) async {
      await tester.tap(
        find.descendant(of: find.byType(NexusTabBar), matching: find.text(label)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('holds home, library, browse and profile in that order', (tester) async {
      await launch(tester);
      auth.settleRestore(_reader);
      await tester.pumpAndSettle();

      final bar = tester.widget<NexusTabBar>(find.byType(NexusTabBar));

      expect(
        bar.tabs.map((tab) => tab.label),
        <String>['Home', 'Library', 'Browse', 'Profile'],
      );
    });

    testWidgets('opens browse from its tab', (tester) async {
      await launch(tester);
      auth.settleRestore(_reader);
      await tester.pumpAndSettle();

      await tap(tester, 'Browse');

      expect(find.byType(BrowseScreen), findsOneWidget);
      expect(tester.widget<NexusTabBar>(find.byType(NexusTabBar)).current, 2);
    });

    testWidgets('opens search from the button beside the tabs', (tester) async {
      await launch(tester);
      auth.settleRestore(_reader);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(CupertinoIcons.search));
      // Pumped rather than settled: the screen spins while the module loads, and a spinner
      // never goes quiet.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(SearchScreen), findsOneWidget);
      // Over the tabs rather than one of them, so the tab underneath is still where it was.
      expect(tester.widget<NexusTabBar>(find.byType(NexusTabBar)).current, 0);
    });

    testWidgets('still reaches profile from the last tab', (tester) async {
      await launch(tester);
      auth.settleRestore(_reader);
      await tester.pumpAndSettle();

      await tap(tester, 'Profile');

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(tester.widget<NexusTabBar>(find.byType(NexusTabBar)).current, 3);
    });
  });

  group('the agreements gate', () {
    const AgreementDocument changed = AgreementDocument(
      document: Agreement.terms,
      version: '2026-10-01',
      url: 'https://example.test/terms',
    );

    testWidgets('holds a session back while a document is waiting', (tester) async {
      await launch(tester);
      // Arrives with the session rather than being fetched after it, which is what keeps the
      // shell from drawing first.
      container
          .read(outstandingAgreementsProvider.notifier)
          .seed(<AgreementDocument>[changed]);

      auth.settleRestore(_reader);
      await tester.pumpAndSettle();

      expect(find.byType(OutstandingAgreementsScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });

    testWidgets('lets a session through when nothing is outstanding', (tester) async {
      await launch(tester);

      auth.settleRestore(_reader);
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('does not put it in the way of signing in', (tester) async {
      await launch(tester);
      container
          .read(outstandingAgreementsProvider.notifier)
          .seed(<AgreementDocument>[changed]);

      auth.settleRestore(null);
      await tester.pumpAndSettle();

      expect(find.byType(SignInScreen), findsOneWidget);
    });
  });
}
