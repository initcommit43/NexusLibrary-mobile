// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'studio_catalogue.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One studio's works, a page at a time.
///
/// Pages add to what is shown rather than replacing it, because a catalogue is read down; and a
/// page that fails to load leaves what is already there in place, so the reader can ask again.

@ProviderFor(StudioCatalogue)
final studioCatalogueProvider = StudioCatalogueFamily._();

/// One studio's works, a page at a time.
///
/// Pages add to what is shown rather than replacing it, because a catalogue is read down; and a
/// page that fails to load leaves what is already there in place, so the reader can ask again.
final class StudioCatalogueProvider
    extends $AsyncNotifierProvider<StudioCatalogue, StudioListing> {
  /// One studio's works, a page at a time.
  ///
  /// Pages add to what is shown rather than replacing it, because a catalogue is read down; and a
  /// page that fails to load leaves what is already there in place, so the reader can ask again.
  StudioCatalogueProvider._({
    required StudioCatalogueFamily super.from,
    required (Source, String) super.argument,
  }) : super(
         retry: null,
         name: r'studioCatalogueProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$studioCatalogueHash();

  @override
  String toString() {
    return r'studioCatalogueProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  StudioCatalogue create() => StudioCatalogue();

  @override
  bool operator ==(Object other) {
    return other is StudioCatalogueProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$studioCatalogueHash() => r'fba640b0e56dc6708ec3f411f74a8e9d114b7dc7';

/// One studio's works, a page at a time.
///
/// Pages add to what is shown rather than replacing it, because a catalogue is read down; and a
/// page that fails to load leaves what is already there in place, so the reader can ask again.

final class StudioCatalogueFamily extends $Family
    with
        $ClassFamilyOverride<
          StudioCatalogue,
          AsyncValue<StudioListing>,
          StudioListing,
          FutureOr<StudioListing>,
          (Source, String)
        > {
  StudioCatalogueFamily._()
    : super(
        retry: null,
        name: r'studioCatalogueProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One studio's works, a page at a time.
  ///
  /// Pages add to what is shown rather than replacing it, because a catalogue is read down; and a
  /// page that fails to load leaves what is already there in place, so the reader can ask again.

  StudioCatalogueProvider call(Source source, String studioId) =>
      StudioCatalogueProvider._(argument: (source, studioId), from: this);

  @override
  String toString() => r'studioCatalogueProvider';
}

/// One studio's works, a page at a time.
///
/// Pages add to what is shown rather than replacing it, because a catalogue is read down; and a
/// page that fails to load leaves what is already there in place, so the reader can ask again.

abstract class _$StudioCatalogue extends $AsyncNotifier<StudioListing> {
  late final _$args = ref.$arg as (Source, String);
  Source get source => _$args.$1;
  String get studioId => _$args.$2;

  FutureOr<StudioListing> build(Source source, String studioId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<StudioListing>, StudioListing>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<StudioListing>, StudioListing>,
              AsyncValue<StudioListing>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
