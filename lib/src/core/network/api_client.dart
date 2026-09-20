import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/data/auth_api.dart';
import '../../features/auth/data/agreements_api.dart';
import '../../features/auth/data/auth_interceptor.dart';
import '../config/app_config.dart';
import '../storage/token_store.dart';
import 'cache_interceptor.dart';

part 'api_client.g.dart';

@Riverpod(keepAlive: true)
AppConfig appConfig(Ref ref) => AppConfig.fromEnvironment();

@Riverpod(keepAlive: true)
TokenStore tokenStore(Ref ref) => TokenStore();

Dio _bareClient(AppConfig config) => Dio(
  BaseOptions(
    baseUrl: config.apiBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
    contentType: Headers.jsonContentType,
  ),
);

/// Carries no interceptor, because the endpoints it serves are the ones a failing renewal
/// would otherwise ask to renew.
@Riverpod(keepAlive: true)
AuthApi authApi(Ref ref) => AuthApi(_bareClient(ref.watch(appConfigProvider)));

/// One store, shared by the authenticated client and the one that replays a renewed request.
/// A shelf asked for on a just-expired token is the same shelf, and is worth holding.
@Riverpod(keepAlive: true)
CacheInterceptor cacheInterceptor(Ref ref) => CacheInterceptor();

@Riverpod(keepAlive: true)
AuthInterceptor authInterceptor(Ref ref) {
  final config = ref.watch(appConfigProvider);
  return AuthInterceptor(
    authApi: ref.watch(authApiProvider),
    tokens: ref.watch(tokenStoreProvider),
    replayClient: _bareClient(config)..interceptors.add(ref.watch(cacheInterceptorProvider)),
    // Read rather than watched, and deferred until it fires: the controller depends on this
    // interceptor, so reaching for it while building would close the loop.
    onSessionLost: () => ref.read(authControllerProvider.notifier).handleSessionLost(),
  );
}

/// The client every feature talks through. Authenticated, and renews itself.
@Riverpod(keepAlive: true)
Dio apiClient(Ref ref) {
  final client = _bareClient(ref.watch(appConfigProvider));
  // The cache goes first so a hit is answered before a token is attached to a request that
  // is not going to be sent.
  client.interceptors.add(ref.watch(cacheInterceptorProvider));
  client.interceptors.add(ref.watch(authInterceptorProvider));
  return client;
}

/// Reads the documents a sign-up form must ask for, and records acceptance afterwards. On the
/// authenticated client because two of its three endpoints are about a particular reader.
@Riverpod(keepAlive: true)
AgreementsApi agreementsApi(Ref ref) => AgreementsApi(ref.watch(apiClientProvider));
