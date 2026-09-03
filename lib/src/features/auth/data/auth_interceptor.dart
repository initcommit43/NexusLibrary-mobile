import 'package:dio/dio.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/storage/token_store.dart';
import 'auth_api.dart';

/// Keeps the access token on outgoing requests and renews it when the server says it has
/// expired.
///
/// Renewals are serialised. The server retires the refresh token it is handed and issues a
/// successor, so two renewals racing would see the slower one present a token that no longer
/// exists and end a session that was never in trouble — which is what happens the moment two
/// screens load at once on a fifteen-minute-old token.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required AuthApi authApi,
    required TokenStore tokens,
    required Dio replayClient,
    required void Function() onSessionLost,
  })  : _authApi = authApi,
        _tokens = tokens,
        _replayClient = replayClient,
        _onSessionLost = onSessionLost;

  static const String _authorizationHeader = 'Authorization';

  /// Marks a request that has already been replayed once, so a server that answers 401 to a
  /// freshly minted token cannot start a loop.
  static const String _replayedKey = 'nexus.replayed';

  final AuthApi _authApi;
  final TokenStore _tokens;

  /// Carries no interceptors of its own, so replaying a request cannot re-enter this one.
  final Dio _replayClient;

  final void Function() _onSessionLost;

  /// Held in memory only. It lasts fifteen minutes, so there is nothing to gain by writing
  /// it to disk and something to lose.
  String? _accessToken;

  Future<String>? _renewal;

  /// Adopts a session opened elsewhere, such as by signing in.
  void adopt(String accessToken) => _accessToken = accessToken;

  void forget() {
    _accessToken = null;
    _renewal = null;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final accessToken = _accessToken;
    if (accessToken != null) {
      options.headers[_authorizationHeader] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401 || err.requestOptions.extra[_replayedKey] == true) {
      handler.next(err);
      return;
    }

    try {
      handler.resolve(await _replay(err.requestOptions, await _renewOnce()));
    } on ApiFailure catch (failure) {
      _onSessionLost();
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          type: DioExceptionType.badResponse,
          error: failure,
        ),
      );
    } on DioException catch (failure) {
      handler.next(failure);
    }
  }

  /// One renewal at a time; everything that arrives while it is in flight awaits its result.
  Future<String> _renewOnce() {
    return _renewal ??= _renew().whenComplete(() => _renewal = null);
  }

  Future<String> _renew() async {
    final stored = await _tokens.read();
    if (stored == null) {
      // Carries 401 although nothing was sent: there is no session left to renew, which is
      // the same thing the server would have said had it been asked.
      throw const ServerFailure(
        'Your session has expired. Please sign in again.',
        status: 401,
      );
    }

    final session = await _authApi.refresh(stored);
    // Persisted before anything is replayed: a crash between the two would otherwise leave
    // the keychain holding a token the server has already retired.
    await _tokens.write(session.refreshToken);
    _accessToken = session.accessToken;
    return session.accessToken;
  }

  Future<Response<dynamic>> _replay(RequestOptions options, String accessToken) {
    final headers = Map<String, dynamic>.from(options.headers)
      ..[_authorizationHeader] = 'Bearer $accessToken';

    return _replayClient.fetch<dynamic>(
      options.copyWith(
        headers: headers,
        extra: <String, dynamic>{...options.extra, _replayedKey: true},
      ),
    );
  }
}
