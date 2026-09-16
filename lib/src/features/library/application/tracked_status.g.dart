// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracked_status.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The reader's own status for a title, or null when it is not in their library.
///
/// Looked up by the catalogue's identity rather than an entry id, because the covers that ask
/// — catalogue shelves, search, a studio's titles — only know the title, not whether anyone
/// tracks it. Read from the library already held, so a screen of covers costs no requests, and
/// a status changed anywhere re-badges every cover showing that title. A cover rebuilds only
/// when its own answer changes, not on every edit to the library.
///
/// Null while the library is still loading too: a cover without a badge is the honest thing
/// to draw before the answer is known.

@ProviderFor(trackedStatus)
final trackedStatusProvider = TrackedStatusFamily._();

/// The reader's own status for a title, or null when it is not in their library.
///
/// Looked up by the catalogue's identity rather than an entry id, because the covers that ask
/// — catalogue shelves, search, a studio's titles — only know the title, not whether anyone
/// tracks it. Read from the library already held, so a screen of covers costs no requests, and
/// a status changed anywhere re-badges every cover showing that title. A cover rebuilds only
/// when its own answer changes, not on every edit to the library.
///
/// Null while the library is still loading too: a cover without a badge is the honest thing
/// to draw before the answer is known.

final class TrackedStatusProvider
    extends
        $FunctionalProvider<TrackingStatus?, TrackingStatus?, TrackingStatus?>
    with $Provider<TrackingStatus?> {
  /// The reader's own status for a title, or null when it is not in their library.
  ///
  /// Looked up by the catalogue's identity rather than an entry id, because the covers that ask
  /// — catalogue shelves, search, a studio's titles — only know the title, not whether anyone
  /// tracks it. Read from the library already held, so a screen of covers costs no requests, and
  /// a status changed anywhere re-badges every cover showing that title. A cover rebuilds only
  /// when its own answer changes, not on every edit to the library.
  ///
  /// Null while the library is still loading too: a cover without a badge is the honest thing
  /// to draw before the answer is known.
  TrackedStatusProvider._({
    required TrackedStatusFamily super.from,
    required (Source, String) super.argument,
  }) : super(
         retry: null,
         name: r'trackedStatusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$trackedStatusHash();

  @override
  String toString() {
    return r'trackedStatusProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<TrackingStatus?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TrackingStatus? create(Ref ref) {
    final argument = this.argument as (Source, String);
    return trackedStatus(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TrackingStatus? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TrackingStatus?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TrackedStatusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$trackedStatusHash() => r'b164129b0205627e153f2780c04edf94c88f3f00';

/// The reader's own status for a title, or null when it is not in their library.
///
/// Looked up by the catalogue's identity rather than an entry id, because the covers that ask
/// — catalogue shelves, search, a studio's titles — only know the title, not whether anyone
/// tracks it. Read from the library already held, so a screen of covers costs no requests, and
/// a status changed anywhere re-badges every cover showing that title. A cover rebuilds only
/// when its own answer changes, not on every edit to the library.
///
/// Null while the library is still loading too: a cover without a badge is the honest thing
/// to draw before the answer is known.

final class TrackedStatusFamily extends $Family
    with $FunctionalFamilyOverride<TrackingStatus?, (Source, String)> {
  TrackedStatusFamily._()
    : super(
        retry: null,
        name: r'trackedStatusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The reader's own status for a title, or null when it is not in their library.
  ///
  /// Looked up by the catalogue's identity rather than an entry id, because the covers that ask
  /// — catalogue shelves, search, a studio's titles — only know the title, not whether anyone
  /// tracks it. Read from the library already held, so a screen of covers costs no requests, and
  /// a status changed anywhere re-badges every cover showing that title. A cover rebuilds only
  /// when its own answer changes, not on every edit to the library.
  ///
  /// Null while the library is still loading too: a cover without a badge is the honest thing
  /// to draw before the answer is known.

  TrackedStatusProvider call(Source source, String externalId) =>
      TrackedStatusProvider._(argument: (source, externalId), from: this);

  @override
  String toString() => r'trackedStatusProvider';
}
