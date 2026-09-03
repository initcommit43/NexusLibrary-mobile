import 'package:dio/dio.dart';

import '../../../core/network/api_failure.dart';
import '../domain/auth_session.dart';
import '../domain/auth_user.dart';

/// The auth endpoints, spoken as a native client.
///
/// Given its own [Dio] deliberately: these calls must not pass through the refresh
/// interceptor, or a failing refresh would try to refresh itself.
class AuthApi {
  AuthApi(this._dio);

  /// `dev.nexus.auth.AuthClient.NATIVE`. Omitting it makes the server treat the caller as a
  /// browser and answer with no refresh token at all — the field is absent rather than null,
  /// so the mistake stays invisible until the first refresh fails, hours later.
  static const String _nativeClient = 'NATIVE';

  final Dio _dio;

  Future<AuthSession> login({required String email, required String password}) {
    return _openSession('/auth/login', <String, dynamic>{
      'email': email,
      'password': password,
      'client': _nativeClient,
    });
  }

  Future<AuthSession> register({
    required String email,
    required String username,
    required String password,
  }) {
    return _openSession('/auth/register', <String, dynamic>{
      'email': email,
      'username': username,
      'password': password,
      'client': _nativeClient,
    });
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
      return _sessionFrom(response.data);
    } on DioException catch (error) {
      throw ApiFailure.from(error);
    }
  }

  AuthSession _sessionFrom(Map<String, dynamic>? body) {
    if (body == null) {
      throw const MalformedResponseFailure('The server returned an empty response.');
    }
    if (body['refreshToken'] == null) {
      throw const MalformedResponseFailure(
        'The server opened a browser session, which this app cannot keep. '
        'The request did not identify itself as a native client.',
      );
    }
    return AuthSession.fromJson(body);
  }
}
