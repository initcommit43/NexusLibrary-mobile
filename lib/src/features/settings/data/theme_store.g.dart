// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(themeStore)
final themeStoreProvider = ThemeStoreProvider._();

final class ThemeStoreProvider
    extends $FunctionalProvider<ThemeStore, ThemeStore, ThemeStore>
    with $Provider<ThemeStore> {
  ThemeStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeStoreHash();

  @$internal
  @override
  $ProviderElement<ThemeStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ThemeStore create(Ref ref) {
    return themeStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeStore>(value),
    );
  }
}

String _$themeStoreHash() => r'c907e374ff9fe9301e2edf56248511c8a42c11c8';
