import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/config/app_config.dart';
import 'package:nexus_library/src/core/network/api_client.dart';
import 'package:nexus_library/src/core/network/cache_interceptor.dart';
import 'package:nexus_library/src/core/storage/token_store.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/auth/domain/agreement.dart';
import 'package:nexus_library/src/features/auth/domain/auth_refusals.dart';
import 'package:nexus_library/src/features/auth/data/auth_api.dart';
import 'package:nexus_library/src/features/auth/data/auth_interceptor.dart';

const Map<String, dynamic> _user = <String, dynamic>{
  'id': 1,
  'email': 'reader@example.com',
  'username': 'reader',
};

class _Server implements HttpClientAdapter {
  bool refreshSucceeds = true;
  bool reachable = true;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (!reachable) {
      throw DioException.connectionError(requestOptions: options, reason: 'offline');
    }
    if (options.path == '/auth/refresh' && !refreshSucceeds) {
      return ResponseBody.fromString(
        jsonEncode(<String, dynamic>{'message': 'Session expired.'}),
        401,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode(<String, dynamic>{
        'accessToken': 'access-2',
        'refreshToken': 'refresh-2',
        'user': _user,
      }),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _RecordingCache extends CacheInterceptor {
  bool cleared = false;

  @override
  void clear() {
    cleared = true;
    super.clear();
  }
}

void main() {
  late _Server server;
  late TokenStore tokens;
  late _RecordingCache cache;
  late ProviderContainer container;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    server = _Server();
    tokens = TokenStore();
    cache = _RecordingCache();

    Dio client() => Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
      ..httpClientAdapter = server;

    final authApi = AuthApi(client());
    container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(AppConfig.forOrigin('https://example.test')),
        tokenStoreProvider.overrideWithValue(tokens),
        cacheInterceptorProvider.overrideWithValue(cache),
        authApiProvider.overrideWithValue(authApi),
        authInterceptorProvider.overrideWithValue(
          AuthInterceptor(
            authApi: authApi,
            tokens: tokens,
            replayClient: client(),
            onSessionLost: () {},
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  test('starts signed out when the keychain holds nothing', () async {
    expect(await container.read(authControllerProvider.future), isNull);
  });

  test('restores a session from the stored token and keeps the rotated one', () async {
    await tokens.write('refresh-1');

    final user = await container.read(authControllerProvider.future);

    expect(user?.username, 'reader');
    expect(await tokens.read(), 'refresh-2');
  });

  test('discards a token the server refuses instead of retrying it forever', () async {
    await tokens.write('stale');
    server.refreshSucceeds = false;

    expect(await container.read(authControllerProvider.future), isNull);
    expect(await tokens.read(), isNull);
  });

  test('keeps the stored token when the server cannot be reached at launch', () async {
    await tokens.write('refresh-1');
    server.reachable = false;

    expect(await container.read(authControllerProvider.future), isNull);
    expect(await tokens.read(), 'refresh-1');
  });

  test('signing in stores the refresh token', () async {
    await container.read(authControllerProvider.future);

    await container
        .read(authControllerProvider.notifier)
        .signIn(login: 'reader', password: 'correct-horse');

    expect(container.read(authControllerProvider).value?.username, 'reader');
    expect(await tokens.read(), 'refresh-2');
  });

  test('registering signs nobody in and keeps the keychain empty', () async {
    await container.read(authControllerProvider.future);

    final outcome = await container.read(authControllerProvider.notifier).register(
      email: 'reader@example.com',
      username: 'reader',
      password: 'correct-horse',
      dateOfBirth: DateTime(2000, 9, 14),
      acceptedAgreements: const <AcceptedAgreement>[],
    );

    // The address has to be confirmed before a session exists, so there is nothing to store
    // and nobody to be signed in as.
    expect(outcome, RegistrationOutcome.awaitingVerification);
    expect(container.read(authControllerProvider).value, isNull);
    expect(await tokens.read(), isNull);
  });

  test('signing out empties the keychain and the state', () async {
    await tokens.write('refresh-1');
    await container.read(authControllerProvider.future);

    await container.read(authControllerProvider.notifier).signOut();

    expect(container.read(authControllerProvider).value, isNull);
    expect(await tokens.read(), isNull);
  });

  test('signing out drops the held responses with the session', () async {
    await tokens.write('refresh-1');
    await container.read(authControllerProvider.future);

    await container.read(authControllerProvider.notifier).signOut();

    expect(cache.cleared, isTrue);
  });
}
