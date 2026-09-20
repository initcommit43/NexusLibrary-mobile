// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_client.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appConfig)
final appConfigProvider = AppConfigProvider._();

final class AppConfigProvider
    extends $FunctionalProvider<AppConfig, AppConfig, AppConfig>
    with $Provider<AppConfig> {
  AppConfigProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appConfigProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appConfigHash();

  @$internal
  @override
  $ProviderElement<AppConfig> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppConfig create(Ref ref) {
    return appConfig(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppConfig value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppConfig>(value),
    );
  }
}

String _$appConfigHash() => r'87f9d20a2d92252672162b2ce97547b7b2479239';

@ProviderFor(tokenStore)
final tokenStoreProvider = TokenStoreProvider._();

final class TokenStoreProvider
    extends $FunctionalProvider<TokenStore, TokenStore, TokenStore>
    with $Provider<TokenStore> {
  TokenStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tokenStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tokenStoreHash();

  @$internal
  @override
  $ProviderElement<TokenStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TokenStore create(Ref ref) {
    return tokenStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TokenStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TokenStore>(value),
    );
  }
}

String _$tokenStoreHash() => r'1a3723cb9c87a80308bd518f02c3e17b42cdd4e8';

/// Carries no interceptor, because the endpoints it serves are the ones a failing renewal
/// would otherwise ask to renew.

@ProviderFor(authApi)
final authApiProvider = AuthApiProvider._();

/// Carries no interceptor, because the endpoints it serves are the ones a failing renewal
/// would otherwise ask to renew.

final class AuthApiProvider
    extends $FunctionalProvider<AuthApi, AuthApi, AuthApi>
    with $Provider<AuthApi> {
  /// Carries no interceptor, because the endpoints it serves are the ones a failing renewal
  /// would otherwise ask to renew.
  AuthApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authApiHash();

  @$internal
  @override
  $ProviderElement<AuthApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthApi create(Ref ref) {
    return authApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthApi>(value),
    );
  }
}

String _$authApiHash() => r'46117ad8341f8637b165994b4abb01541f75e3ca';

/// One store, shared by the authenticated client and the one that replays a renewed request.
/// A shelf asked for on a just-expired token is the same shelf, and is worth holding.

@ProviderFor(cacheInterceptor)
final cacheInterceptorProvider = CacheInterceptorProvider._();

/// One store, shared by the authenticated client and the one that replays a renewed request.
/// A shelf asked for on a just-expired token is the same shelf, and is worth holding.

final class CacheInterceptorProvider
    extends
        $FunctionalProvider<
          CacheInterceptor,
          CacheInterceptor,
          CacheInterceptor
        >
    with $Provider<CacheInterceptor> {
  /// One store, shared by the authenticated client and the one that replays a renewed request.
  /// A shelf asked for on a just-expired token is the same shelf, and is worth holding.
  CacheInterceptorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cacheInterceptorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cacheInterceptorHash();

  @$internal
  @override
  $ProviderElement<CacheInterceptor> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CacheInterceptor create(Ref ref) {
    return cacheInterceptor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CacheInterceptor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CacheInterceptor>(value),
    );
  }
}

String _$cacheInterceptorHash() => r'db3438252cf261f5828ce28a6b946d1610bc96fe';

@ProviderFor(authInterceptor)
final authInterceptorProvider = AuthInterceptorProvider._();

final class AuthInterceptorProvider
    extends
        $FunctionalProvider<AuthInterceptor, AuthInterceptor, AuthInterceptor>
    with $Provider<AuthInterceptor> {
  AuthInterceptorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authInterceptorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authInterceptorHash();

  @$internal
  @override
  $ProviderElement<AuthInterceptor> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthInterceptor create(Ref ref) {
    return authInterceptor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthInterceptor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthInterceptor>(value),
    );
  }
}

String _$authInterceptorHash() => r'26bce4944a3e4e7b61c39c16c5c41290ba7b31f1';

/// The client every feature talks through. Authenticated, and renews itself.

@ProviderFor(apiClient)
final apiClientProvider = ApiClientProvider._();

/// The client every feature talks through. Authenticated, and renews itself.

final class ApiClientProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// The client every feature talks through. Authenticated, and renews itself.
  ApiClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiClientHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return apiClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$apiClientHash() => r'38065b1b7dfb560ae7b03b707bf9c9987f029b1c';

/// Reads the documents a sign-up form must ask for, and records acceptance afterwards. On the
/// authenticated client because two of its three endpoints are about a particular reader.

@ProviderFor(agreementsApi)
final agreementsApiProvider = AgreementsApiProvider._();

/// Reads the documents a sign-up form must ask for, and records acceptance afterwards. On the
/// authenticated client because two of its three endpoints are about a particular reader.

final class AgreementsApiProvider
    extends $FunctionalProvider<AgreementsApi, AgreementsApi, AgreementsApi>
    with $Provider<AgreementsApi> {
  /// Reads the documents a sign-up form must ask for, and records acceptance afterwards. On the
  /// authenticated client because two of its three endpoints are about a particular reader.
  AgreementsApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'agreementsApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$agreementsApiHash();

  @$internal
  @override
  $ProviderElement<AgreementsApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AgreementsApi create(Ref ref) {
    return agreementsApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AgreementsApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AgreementsApi>(value),
    );
  }
}

String _$agreementsApiHash() => r'dd38664249e72f602ba3a406e205c2c169b6b137';
