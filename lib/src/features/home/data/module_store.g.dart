// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'module_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(moduleStore)
final moduleStoreProvider = ModuleStoreProvider._();

final class ModuleStoreProvider
    extends $FunctionalProvider<ModuleStore, ModuleStore, ModuleStore>
    with $Provider<ModuleStore> {
  ModuleStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'moduleStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$moduleStoreHash();

  @$internal
  @override
  $ProviderElement<ModuleStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ModuleStore create(Ref ref) {
    return moduleStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ModuleStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ModuleStore>(value),
    );
  }
}

String _$moduleStoreHash() => r'1e82a2a57ca29a9e30ddf397b744f38f9564879a';
