import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/app.dart';
import 'package:nexus_library/src/core/ui/nexus_tab_bar.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/auth/domain/auth_user.dart';
import 'package:nexus_library/src/features/auth/presentation/register_screen.dart';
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

void main() {
  late _FakeAuthController auth;
  late ProviderContainer container;

  /// Everything is built here rather than in `setUp`, which runs outside the fake-async zone
  /// a widget test pumps in: a completer created there never completes while frames run.
  Future<void> launch(WidgetTester tester) async {
    auth = _FakeAuthController();
    container = ProviderContainer(
      overrides: [authControllerProvider.overrideWith(() => auth)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const NexusLibraryApp()),
    );
  }

  testWidgets('holds the splash until the stored token has been tried', (tester) async {
    await launch(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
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
}
