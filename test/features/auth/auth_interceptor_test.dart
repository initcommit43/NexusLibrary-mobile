import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/storage/token_store.dart';
import 'package:nexus_library/src/features/auth/data/auth_api.dart';
import 'package:nexus_library/src/features/auth/data/auth_exception.dart';
import 'package:nexus_library/src/features/auth/data/auth_interceptor.dart';

const Map<String, dynamic> _user = <String, dynamic>{
  'id': 1,
  'email': 'reader@example.com',
  'username': 'reader',
};

ResponseBody _json(Map<String, dynamic> body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: <String, List<String>>{
    Headers.contentTypeHeader: <String>[Headers.jsonContentType],
  },
);

/// Answers protected requests only for the current access token, and hands out a rotated
/// pair on refresh — the behaviour the interceptor is written against.
class _Server implements HttpClientAdapter {
  int refreshCalls = 0;
  bool refreshSucceeds = true;
  bool acceptsRenewedToken = true;

  /// Held open to keep a renewal in flight while other requests pile up behind it.
  Completer<void>? gate;

  final List<RequestOptions> protectedRequests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/auth/refresh') {
      refreshCalls++;
      await gate?.future;
      if (!refreshSucceeds) {
        return _json(<String, dynamic>{'message': 'Session expired.'}, status: 401);
      }
      return _json(<String, dynamic>{
        'accessToken': 'access-2',
        'refreshToken': 'refresh-2',
        'user': _user,
      });
    }

    protectedRequests.add(options);
    final bearer = options.headers['Authorization'];
    if (bearer == 'Bearer access-2' && acceptsRenewedToken) {
      return _json(<String, dynamic>{'ok': true});
    }
    return _json(<String, dynamic>{'message': 'Access token expired.'}, status: 401);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Server server;
  late Dio dio;
  late TokenStore tokens;
  late AuthInterceptor interceptor;
  late int sessionsLost;

  Dio client() => Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
    ..httpClientAdapter = server;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    server = _Server();
    sessionsLost = 0;
    tokens = TokenStore();
    await tokens.write('refresh-1');

    dio = client();
    interceptor = AuthInterceptor(
      authApi: AuthApi(client()),
      tokens: tokens,
      replayClient: client(),
      onSessionLost: () => sessionsLost++,
    );
    dio.interceptors.add(interceptor);
  });

  test('attaches the access token it is holding', () async {
    interceptor.adopt('access-2');

    await dio.get<dynamic>('/library');

    expect(server.protectedRequests.single.headers['Authorization'], 'Bearer access-2');
  });

  test('renews once on 401 and replays the original request', () async {
    interceptor.adopt('access-1');

    final response = await dio.get<dynamic>('/library');

    expect(response.statusCode, 200);
    expect(server.refreshCalls, 1);
    expect(server.protectedRequests.last.headers['Authorization'], 'Bearer access-2');
  });

  test('persists the rotated refresh token', () async {
    interceptor.adopt('access-1');

    await dio.get<dynamic>('/library');

    expect(await tokens.read(), 'refresh-2');
  });

  test('two requests expiring together cause exactly one renewal', () async {
    interceptor.adopt('access-1');
    server.gate = Completer<void>();

    final first = dio.get<dynamic>('/library');
    final second = dio.get<dynamic>('/shelves');
    // Let both reach the server, fail, and queue behind the renewal before it is allowed
    // to finish. Without single-flighting, the second would present a retired token.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    server.gate!.complete();

    final responses = await Future.wait<Response<dynamic>>(<Future<Response<dynamic>>>[
      first,
      second,
    ]);

    expect(server.refreshCalls, 1);
    expect(responses.map((r) => r.statusCode), everyElement(200));
  });

  test('a renewal refused by the server ends the session once', () async {
    interceptor.adopt('access-1');
    server.refreshSucceeds = false;

    await expectLater(
      dio.get<dynamic>('/library'),
      throwsA(
        isA<DioException>().having((e) => e.error, 'error', isA<AuthException>()),
      ),
    );
    expect(sessionsLost, 1);
  });

  test('does not renew when there is no stored refresh token', () async {
    await tokens.clear();
    interceptor.adopt('access-1');

    await expectLater(dio.get<dynamic>('/library'), throwsA(isA<DioException>()));

    expect(server.refreshCalls, 0);
    expect(sessionsLost, 1);
  });

  test('replays at most once, so a persistent 401 cannot loop', () async {
    interceptor.adopt('access-1');
    server.acceptsRenewedToken = false;

    await expectLater(dio.get<dynamic>('/library'), throwsA(isA<DioException>()));

    expect(server.refreshCalls, 1);
    expect(server.protectedRequests, hasLength(2));
  });
}
