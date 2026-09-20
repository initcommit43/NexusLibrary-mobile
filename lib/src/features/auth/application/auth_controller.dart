import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';
import '../domain/agreement.dart';
import '../domain/auth_refusals.dart';
import '../domain/auth_session.dart';
import 'outstanding_agreements.dart';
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
    } on ServerFailure {
      // A refusal is the ordinary end of a long absence: the token is spent, so there is
      // nothing to retry and nothing worth telling the person about.
      await tokens.clear();
      return null;
    } on ApiFailure {
      // Unreachable, or an answer this client could not read. Nothing has been said about
      // the token, so it is kept and tried again next launch: discarding it here would cost
      // someone their session for opening the app on a train. Returning rather than
      // rethrowing is deliberate too — a provider that throws is retried with backoff, and
      // the launch gate would sit on the splash for as long as that went on.
      return null;
    }
  }

  Future<void> signIn({required String login, required String password}) async {
    state = const AsyncLoading<AuthUser?>();
    state = await AsyncValue.guard(
      () async => _adopt(
        await ref.read(authApiProvider).login(login: login, password: password),
      ),
    );
  }

  /// Creates the account and deliberately does not sign in: no session exists until the
  /// address is confirmed, so [state] stays at nobody either way.
  ///
  /// Answers what happened rather than leaving it in [state], because three of the refusals
  /// are not a filled-in box being wrong and the form has to say different things about them.
  /// The failure still reaches [state] so the existing inline message keeps working.
  Future<RegistrationOutcome> register({
    required String email,
    required String username,
    required String password,
    required DateTime dateOfBirth,
    required List<AcceptedAgreement> acceptedAgreements,
  }) async {
    state = const AsyncLoading<AuthUser?>();
    try {
      await ref.read(authApiProvider).register(
        email: email,
        username: username,
        password: password,
        dateOfBirth: dateOfBirth,
        acceptedAgreements: acceptedAgreements,
      );
      state = const AsyncData<AuthUser?>(null);
      return RegistrationOutcome.awaitingVerification;
    } on ApiFailure catch (failure, stack) {
      state = AsyncError<AuthUser?>(failure, stack);
      return RegistrationOutcome.of(failure);
    }
  }

  /// Sends another confirmation link, for the account that exists but was never confirmed.
  Future<void> resendVerification(String email) =>
      ref.read(authApiProvider).resendVerification(email);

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

  /// Drops the session locally. Called by the interceptor when a renewal is refused, which
  /// can happen while no screen is waiting on anything, and after the account is deleted,
  /// when there is no session left to end.
  Future<void> handleSessionLost() => _forget();

  /// Takes over a session the server issued in place of this one. Changing a password ends
  /// every session and starts one more; keeping the replacement here is what stops the app
  /// holding a refresh token the server has already retired.
  Future<void> adoptSession(AuthSession session) async {
    state = AsyncData<AuthUser?>(await _adopt(session));
  }

  /// Records an edit the reader made to their own account, so nothing carries on showing the
  /// name or address they just replaced.
  void adoptUser(AuthUser user) => state = AsyncData<AuthUser?>(user);

  Future<AuthUser> _adopt(AuthSession session) async {
    await ref.read(tokenStoreProvider).write(session.refreshToken);
    ref.read(authInterceptorProvider).adopt(session.accessToken);
    // Handed on rather than fetched again. The session already says what is outstanding, and
    // asking a second time would let the shell draw before the answer came back.
    ref.read(outstandingAgreementsProvider.notifier).seed(session.outstandingAgreements);
    return session.user;
  }

  Future<void> _forget() async {
    await ref.read(tokenStoreProvider).clear();
    ref.read(authInterceptorProvider).forget();
    // Held responses go with the session. They are shelf listings rather than anything
    // personal, but the device may be about to be handed to somebody else.
    ref.read(cacheInterceptorProvider).clear();
    ref.read(outstandingAgreementsProvider.notifier).seed(const <AgreementDocument>[]);
    state = const AsyncData<AuthUser?>(null);
  }
}
