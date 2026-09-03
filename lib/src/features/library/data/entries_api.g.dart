// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entries_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(entriesApi)
final entriesApiProvider = EntriesApiProvider._();

final class EntriesApiProvider
    extends $FunctionalProvider<EntriesApi, EntriesApi, EntriesApi>
    with $Provider<EntriesApi> {
  EntriesApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'entriesApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$entriesApiHash();

  @$internal
  @override
  $ProviderElement<EntriesApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  EntriesApi create(Ref ref) {
    return entriesApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EntriesApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EntriesApi>(value),
    );
  }
}

String _$entriesApiHash() => r'9f8187d72156266ef7aa600b3d7a7cc7252c4404';
