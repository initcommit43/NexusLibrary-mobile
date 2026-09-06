// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'view_mode_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(viewModeStore)
final viewModeStoreProvider = ViewModeStoreProvider._();

final class ViewModeStoreProvider
    extends $FunctionalProvider<ViewModeStore, ViewModeStore, ViewModeStore>
    with $Provider<ViewModeStore> {
  ViewModeStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'viewModeStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$viewModeStoreHash();

  @$internal
  @override
  $ProviderElement<ViewModeStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ViewModeStore create(Ref ref) {
    return viewModeStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ViewModeStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ViewModeStore>(value),
    );
  }
}

String _$viewModeStoreHash() => r'1f1f7d958d8214d5133604916ce743b501f071ba';
