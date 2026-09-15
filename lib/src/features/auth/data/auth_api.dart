import 'package:dio/dio.dart';

import '../../../core/network/api_failure.dart';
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

  Future<AuthSession> register({
    required String email,
    required String username,
    required String password,
    required DateTime dateOfBirth,
  }) {
    return _openSession(
      '/auth/register',
      nativeSessionRequest(<String, dynamic>{
        'email': email,
        'username': username,
        'password': password,
        'dateOfBirth': _calendarDate(dateOfBirth),
      }),
    );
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
