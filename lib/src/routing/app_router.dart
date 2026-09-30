import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/auth/application/auth_controller.dart';
import '../features/auth/application/outstanding_agreements.dart';
import '../features/activity/presentation/activity_screen.dart';
import '../features/browse/presentation/browse_screen.dart';
import '../features/auth/domain/agreement.dart';
import '../features/auth/presentation/agreement_document_screen.dart';
import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/outstanding_agreements_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/presentation/reset_password_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/auth/presentation/verify_email_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/home/presentation/module_picker_screen.dart';
import '../features/library/presentation/library_screen.dart';
import '../features/media/presentation/media_detail_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/settings/presentation/clear_library_screen.dart';
import '../features/settings/presentation/credits_screen.dart';
import '../features/settings/presentation/date_of_birth_screen.dart';
import '../features/settings/presentation/mature_content_screen.dart';
import '../features/settings/presentation/password_edit_screen.dart';
import '../features/settings/presentation/profile_edit_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/browse/presentation/shelf_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/studio/presentation/studio_screen.dart';
import 'app_shell.dart';
import 'app_routes.dart';
import 'detail_routes.dart';
import 'splash_screen.dart';

part 'app_router.g.dart';

/// The session, in the shape go_router asks for: it refreshes on a [Listenable] rather than
/// on a provider.
class _SessionGate extends ChangeNotifier {
  _SessionGate(Ref ref) {
    ref.listen(authControllerProvider, (_, next) {
      // Signing in passes through loading too, so only the first settled state ends the
      // launch-time restore; without this the splash would flash on every sign-in attempt.
      _restored |= !next.isLoading;
      _signedIn = next.value != null;
      notifyListeners();
    }, fireImmediately: true);

    // The list arrives with the session, so this is known at the moment there is one to gate
    // and there is no window in which the shell draws first.
    ref.listen(outstandingAgreementsProvider, (_, next) {
      _outstanding = next.isNotEmpty;
      notifyListeners();
    }, fireImmediately: true);
  }

  bool _restored = false;
  bool _signedIn = false;
  bool _outstanding = false;

  /// Whether the stored refresh token has been tried. Nothing is known before it has.
  bool get restored => _restored;

  bool get signedIn => _signedIn;

  /// Whether a document the reader already accepted has changed since.
  bool get hasOutstanding => _outstanding;
}

/// A pushed screen that a rightward drag from the edge takes you back from.
///
/// Cupertino's page carries that gesture on every platform, not only iOS, so the same swipe
/// works in the Android build the development loop runs on.
Page<void> _swipeable(GoRouterState state, Widget child) =>
    CupertinoPage<void>(key: state.pageKey, child: child);

/// The query parameter the splash holds an interrupted location in.
const String _heldLocation = 'from';

/// [held] only if it is somewhere inside this app. Anything else — an absolute URL, or the
/// splash itself, which would send the redirect round in a circle — is dropped.
String? _returnTo(String? held) {
  if (held == null || !held.startsWith('/') || held.startsWith('//')) {
    return null;
  }
  return Uri.parse(held).path == AppRoute.splash.path ? null : held;
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final gate = _SessionGate(ref);
  ref.onDispose(gate.dispose);

  return GoRouter(
    initialLocation: AppRoute.splash.path,
    refreshListenable: gate,
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (!gate.restored) {
        if (location == AppRoute.splash.path) {
          return null;
        }
        // A link that launched the app arrives before the session is known. Carried through
        // the splash rather than dropped, or a mailed token would be lost on a cold start.
        return Uri(
          path: AppRoute.splash.path,
          queryParameters: <String, String>{_heldLocation: state.uri.toString()},
        ).toString();
      }
      if (location == AppRoute.splash.path) {
        final held = _returnTo(state.uri.queryParameters[_heldLocation]);
        // Handed back to this redirect as a fresh location, so the rules below still decide
        // whether this session may see it.
        if (held != null) {
          return held;
        }
      }

      // Every screen a person with no session is allowed to reach. Forgetting a password is
      // one of them: someone who cannot sign in cannot be asked to sign in first.
      final signingIn =
          location == AppRoute.signIn.path ||
          location == AppRoute.register.path ||
          location == AppRoute.forgotPassword.path ||
          location == AppRoute.resetPassword.path ||
          location == AppRoute.verifyEmail.path;
      if (!gate.signedIn) {
        return signingIn ? null : AppRoute.signIn.path;
      }
      // Nothing else is reachable while a document is waiting to be accepted again.
      if (gate.hasOutstanding) {
        return location == AppRoute.agreements.path ? null : AppRoute.agreements.path;
      }
      if (location == AppRoute.agreements.path) {
        return AppRoute.home.path;
      }

      // The splash and the sign-in screens are dead ends once there is a session; everything
      // else the person asked for is theirs to see, so leave it alone.
      return signingIn || location == AppRoute.splash.path ? AppRoute.home.path : null;
    },
    routes: [
      GoRoute(
        path: AppRoute.splash.path,
        name: AppRoute.splash.name,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoute.signIn.path,
        name: AppRoute.signIn.name,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoute.register.path,
        name: AppRoute.register.name,
        pageBuilder: (context, state) => _swipeable(state, const RegisterScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoute.home.path,
                name: AppRoute.home.name,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoute.library.path,
                name: AppRoute.library.name,
                builder: (context, state) => const LibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoute.browse.path,
                name: AppRoute.browse.name,
                builder: (context, state) => const BrowseScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoute.profile.path,
                name: AppRoute.profile.name,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoute.modules.path,
        name: AppRoute.modules.name,
        pageBuilder: (context, state) => _swipeable(state, const ModulePickerScreen()),
      ),
      GoRoute(
        path: AppRoute.activity.path,
        name: AppRoute.activity.name,
        pageBuilder: (context, state) => _swipeable(state, const ActivityScreen()),
      ),
      GoRoute(
        path: AppRoute.forgotPassword.path,
        name: AppRoute.forgotPassword.name,
        pageBuilder: (context, state) => _swipeable(state, const ForgotPasswordScreen()),
      ),
      GoRoute(
        path: AppRoute.resetPassword.path,
        name: AppRoute.resetPassword.name,
        builder: (context, state) =>
            ResetPasswordScreen(token: state.uri.queryParameters['token']),
      ),
      GoRoute(
        path: AppRoute.verifyEmail.path,
        name: AppRoute.verifyEmail.name,
        builder: (context, state) =>
            VerifyEmailScreen(token: state.uri.queryParameters['token']),
      ),
      GoRoute(
        path: AppRoute.agreements.path,
        name: AppRoute.agreements.name,
        pageBuilder: (context, state) =>
            _swipeable(state, const OutstandingAgreementsScreen()),
      ),
      GoRoute(
        path: AppRoute.settings.path,
        name: AppRoute.settings.name,
        pageBuilder: (context, state) => _swipeable(state, const SettingsScreen()),
      ),
      GoRoute(
        path: AppRoute.profileEdit.path,
        name: AppRoute.profileEdit.name,
        pageBuilder: (context, state) => _swipeable(state, const ProfileEditScreen()),
      ),
      GoRoute(
        path: AppRoute.passwordEdit.path,
        name: AppRoute.passwordEdit.name,
        pageBuilder: (context, state) => _swipeable(state, const PasswordEditScreen()),
      ),
      GoRoute(
        path: AppRoute.matureContent.path,
        name: AppRoute.matureContent.name,
        pageBuilder: (context, state) => _swipeable(state, const MatureContentScreen()),
      ),
      GoRoute(
        path: AppRoute.dateOfBirth.path,
        name: AppRoute.dateOfBirth.name,
        pageBuilder: (context, state) => _swipeable(state, const DateOfBirthScreen()),
      ),
      GoRoute(
        path: AppRoute.clearLibrary.path,
        name: AppRoute.clearLibrary.name,
        pageBuilder: (context, state) => _swipeable(state, const ClearLibraryScreen()),
      ),
      GoRoute(
        path: AppRoute.credits.path,
        name: AppRoute.credits.name,
        pageBuilder: (context, state) => _swipeable(state, const CreditsScreen()),
      ),
      GoRoute(
        path: AppRoute.agreementDocument.path,
        name: AppRoute.agreementDocument.name,
        pageBuilder: (context, state) {
          final wire = state.pathParameters['document'];
          final document = Agreement.values.firstWhere(
            (candidate) => candidate.wire == wire,
            orElse: () => Agreement.terms,
          );
          return _swipeable(state, AgreementDocumentScreen(document: document));
        },
      ),
      GoRoute(
        path: AppRoute.search.path,
        name: AppRoute.search.name,
        pageBuilder: (context, state) => _swipeable(state, const SearchScreen()),
      ),
      GoRoute(
        path: AppRoute.shelf.path,
        name: AppRoute.shelf.name,
        pageBuilder: (context, state) => _swipeable(
          state,
          ShelfScreen(
            mediaType: mediaTypeFromPath(state.pathParameters['mediaType']),
            shelfId: state.pathParameters['shelf']!,
            label: state.uri.queryParameters['label'] ?? '',
          ),
        ),
      ),
      // Above the shell rather than inside a branch: a title is reached from every tab, and the
      // tab it was opened from should still be there, as it was, when it is swiped away.
      GoRoute(
        path: AppRoute.media.path,
        name: AppRoute.media.name,
        pageBuilder: (context, state) => _swipeable(
          state,
          MediaDetailScreen(
            source: sourceFromPath(state.pathParameters['source']),
            externalId: state.pathParameters['externalId']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoute.studio.path,
        name: AppRoute.studio.name,
        pageBuilder: (context, state) => _swipeable(
          state,
          StudioScreen(
            source: sourceFromPath(state.pathParameters['source']),
            studioId: state.pathParameters['studioId']!,
          ),
        ),
      ),
    ],
  );
}
