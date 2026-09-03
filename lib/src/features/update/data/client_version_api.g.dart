// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_version_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(clientVersionApi)
final clientVersionApiProvider = ClientVersionApiProvider._();

final class ClientVersionApiProvider
    extends
        $FunctionalProvider<
          ClientVersionApi,
          ClientVersionApi,
          ClientVersionApi
        >
    with $Provider<ClientVersionApi> {
  ClientVersionApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clientVersionApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clientVersionApiHash();

  @$internal
  @override
  $ProviderElement<ClientVersionApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ClientVersionApi create(Ref ref) {
    return clientVersionApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ClientVersionApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ClientVersionApi>(value),
    );
  }
}

String _$clientVersionApiHash() => r'e28de716d39d66a999549841fa1a40299837cfe7';
