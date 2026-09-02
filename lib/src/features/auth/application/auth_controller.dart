import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../data/auth_exception.dart';
import '../domain/auth_session.dart';
import '../domain/auth_user.dart';

part 'auth_controller.g.dart';

/// Who is signed in, or null for nobody.
///
/// The access token is not part of this state: it lives in the interceptor, which is the only
/// thing that needs it, and keeping it out of the widget tree keeps it out of anything that
/// dumps state for diagnostics.
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  Future<AuthUser?> build() => _restore();

  /// Trades a stored refresh token for a live session on launch. The token rotates on every
  /// use, so this is also what proves the stored one is still good.
  Future<AuthUser?> _restore() async {
    final tokens = ref.read(tokenStoreProvider);
    final stored = await tokens.read();
    if (stored == null) {
      return null;
    }

    try {
      return await _adopt(await ref.read(authApiProvider).refresh(stored));
    } on AuthException {
      // Refused rather than unreachable is the ordinary end of a long absence; there is
      // nothing to retry and nothing worth telling the person about.
      await tokens.clear();
      return null;
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    state = const AsyncLoading<AuthUser?>();
    state = await AsyncValue.guard(
      () async => _adopt(
        await ref.read(authApiProvider).login(email: email, password: password),
      ),
    );
  }

  Future<void> register({
    required String email,
    required String username,
    required String password,
  }) async {
    state = const AsyncLoading<AuthUser?>();
    state = await AsyncValue.guard(
      () async => _adopt(
        await ref
            .read(authApiProvider)
            .register(email: email, username: username, password: password),
      ),
    );
  }

  /// Ends this session everywhere it is known: on the server, in the keychain, and in memory.
  Future<void> signOut() async {
    final tokens = ref.read(tokenStoreProvider);
    final stored = await tokens.read();
    if (stored != null) {
      await ref.read(authApiProvider).logout(stored);
    }
    await _forget();
  }

  /// What a lost phone needs. Reports failure rather than swallowing it, because a person who
  /// asked for this needs to know whether it happened.
  Future<void> signOutEverywhere() async {
    await ref.read(apiClientProvider).post<void>('/auth/logout-all');
    await _forget();
  }

  /// Called by the interceptor when a renewal is refused, which can happen while no screen is
  /// waiting on anything.
  Future<void> handleSessionLost() => _forget();

  Future<AuthUser> _adopt(AuthSession session) async {
    await ref.read(tokenStoreProvider).write(session.refreshToken);
    ref.read(authInterceptorProvider).adopt(session.accessToken);
    return session.user;
  }

  Future<void> _forget() async {
    await ref.read(tokenStoreProvider).clear();
    ref.read(authInterceptorProvider).forget();
    state = const AsyncData<AuthUser?>(null);
  }
}
