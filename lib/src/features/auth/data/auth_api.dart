import 'package:dio/dio.dart';

import '../../../core/network/api_failure.dart';
import '../domain/agreement.dart';
import '../domain/auth_session.dart';
import '../domain/auth_user.dart';
import 'session_wire.dart';

/// The auth endpoints, spoken as a native client.
///
/// Given its own [Dio] deliberately: these calls must not pass through the refresh
/// interceptor, or a failing refresh would try to refresh itself.
class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  /// [login] is a username or an email address. Working out which is left to the server.
  Future<AuthSession> login({required String login, required String password}) {
    return _openSession(
      '/auth/login',
      nativeSessionRequest(<String, dynamic>{'login': login, 'password': password}),
    );
  }

  /// Creates the account and opens no session: the server answers 202 with an empty body and
  /// mails a confirmation link, which the reader follows before signing in normally.
  ///
  /// [acceptedAgreements] names the exact documents and versions this app rendered, read from
  /// `GET /agreements`. An empty list is a supported path rather than a failure — the server
  /// reads it as a client predating the field and records the terms and privacy policy only,
  /// leaving anything else outstanding for the next sign-in.
  Future<void> register({
    required String email,
    required String username,
    required String password,
    required DateTime dateOfBirth,
    required List<AcceptedAgreement> acceptedAgreements,
  }) async {
    try {
      await _dio.post<void>(
        '/auth/register',
        data: nativeSessionRequest(<String, dynamic>{
          'email': email,
          'username': username,
          'password': password,
          'dateOfBirth': _calendarDate(dateOfBirth),
          // Superseded by acceptedAgreements and still asserted true on the server, so both
          // go: the boolean says a box was ticked, the list says which texts were shown.
          'acceptedTerms': true,
          'acceptedAgreements': <Map<String, dynamic>>[
            for (final agreement in acceptedAgreements) agreement.toJson(),
          ],
        }),
      );
    } on DioException catch (error) {
      throw ApiFailure.from(error);
    }
  }

  /// Spends a mailed confirmation link. Opens no session: the reader signs in afterwards.
  ///
  /// A dead link answers 410, which is how a caller tells "ask for a new one" apart from a
  /// failure that trying again might fix.
  Future<void> verifyEmail(String token) async {
    try {
      await _dio.post<void>('/auth/verify-email', data: <String, dynamic>{'token': token});
    } on DioException catch (error) {
      throw ApiFailure.from(error);
    }
  }

  /// Sends another confirmation link. For the reader whose password was right but whose
  /// address was never confirmed.
  Future<void> resendVerification(String email) async {
    try {
      await _dio.post<void>(
        '/auth/verify-email/resend',
        data: <String, dynamic>{'email': email},
      );
    } on DioException catch (error) {
      throw ApiFailure.from(error);
    }
  }

  /// Asks for a password reset link.
  ///
  /// Answers 204 whatever happened: no account, a real account, and an address already over
  /// its cap of five links an hour are deliberately indistinguishable. So there is nothing to
  /// return, and whatever is shown afterwards must never imply the address was found.
  ///
  /// `client` is sent explicitly because it is *optional* on this endpoint, unlike login and
  /// register, and an absent one is read as `WEB` — the strict path, which demands a Turnstile
  /// token no native client can produce.
  Future<void> forgotPassword(String email) async {
    try {
      await _dio.post<void>(
        '/auth/forgot-password',
        data: <String, dynamic>{'email': email, 'client': nativeClient},
      );
    } on DioException catch (error) {
      throw ApiFailure.from(error);
    }
  }

  /// Sets a new password from a mailed token.
  ///
  /// Opens no session on purpose — the reader signs in with the new password afterwards — and
  /// ends every other session the account has, which is the point of resetting one.
  Future<void> resetPassword({required String token, required String password}) async {
    try {
      await _dio.post<void>(
        '/auth/reset-password',
        data: <String, dynamic>{'token': token, 'password': password},
      );
    } on DioException catch (error) {
      throw ApiFailure.from(error);
    }
  }

  /// Trades the stored token for its successor. The old one is retired server-side by this
  /// call, so the result must be persisted before anything else uses the session.
  Future<AuthSession> refresh(String refreshToken) {
    return _openSession('/auth/refresh', <String, dynamic>{'refreshToken': refreshToken});
  }

  /// Ends this one session. Failure is swallowed on purpose: signing out locally cannot be
  /// made to depend on the network, and the row expires on its own if this never lands.
  Future<void> logout(String refreshToken) async {
    try {
      await _dio.post<void>(
        '/auth/logout',
        data: <String, dynamic>{'refreshToken': refreshToken},
      );
    } on DioException {
      return;
    }
  }

  /// Ends every session the account has. What a lost phone needs, so its failure must be
  /// reported rather than swallowed.
  Future<void> logoutEverywhere() async {
    try {
      await _dio.post<void>('/auth/logout-all');
    } on DioException catch (error) {
      throw ApiFailure.from(error);
    }
  }

  Future<AuthUser> me() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/auth/me');
      final body = response.data;
      if (body == null) {
        throw const MalformedResponseFailure('The server returned an empty response.');
      }
      return AuthUser.fromJson(body);
    } on DioException catch (error) {
      throw ApiFailure.from(error);
    }
  }

  Future<AuthSession> _openSession(String path, Map<String, dynamic> body) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(path, data: body);
      return readSession(response.data);
    } on DioException catch (error) {
      throw ApiFailure.from(error);
    }
  }
}

/// The server reads a `LocalDate`. Built by hand rather than cut from [DateTime.toIso8601String]
/// so no time or zone rides along to move a birthday across midnight.
String _calendarDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
