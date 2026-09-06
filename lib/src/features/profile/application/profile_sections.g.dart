// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_sections.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The image at the head of the profile, or null for a reader who never chose one.

@ProviderFor(profileBanner)
final profileBannerProvider = ProfileBannerProvider._();

/// The image at the head of the profile, or null for a reader who never chose one.

final class ProfileBannerProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProfileBanner?>,
          ProfileBanner?,
          FutureOr<ProfileBanner?>
        >
    with $FutureModifier<ProfileBanner?>, $FutureProvider<ProfileBanner?> {
  /// The image at the head of the profile, or null for a reader who never chose one.
  ProfileBannerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileBannerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileBannerHash();

  @$internal
  @override
  $FutureProviderElement<ProfileBanner?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProfileBanner?> create(Ref ref) {
    return profileBanner(ref);
  }
}

String _$profileBannerHash() => r'b896c6bfdf0267a8fba631e9a8a41904bf10b048';

/// The days behind today that saw anything, for the map.

@ProviderFor(activityHistory)
final activityHistoryProvider = ActivityHistoryProvider._();

/// The days behind today that saw anything, for the map.

final class ActivityHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ActivityDay>>,
          List<ActivityDay>,
          FutureOr<List<ActivityDay>>
        >
    with
        $FutureModifier<List<ActivityDay>>,
        $FutureProvider<List<ActivityDay>> {
  /// The days behind today that saw anything, for the map.
  ActivityHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activityHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activityHistoryHash();

  @$internal
  @override
  $FutureProviderElement<List<ActivityDay>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ActivityDay>> create(Ref ref) {
    return activityHistory(ref);
  }
}

String _$activityHistoryHash() => r'8dcf6270cc362deda9990d960da1a6eb5ebe37ae';

/// The titles the reader marked, in the order they arranged them.
///
/// Read off the library rather than fetched: it is the same list, already loaded, and a
/// second call would only be a second chance to disagree with itself.

@ProviderFor(favouriteEntries)
final favouriteEntriesProvider = FavouriteEntriesProvider._();

/// The titles the reader marked, in the order they arranged them.
///
/// Read off the library rather than fetched: it is the same list, already loaded, and a
/// second call would only be a second chance to disagree with itself.

final class FavouriteEntriesProvider
    extends
        $FunctionalProvider<
          List<TrackedItem>,
          List<TrackedItem>,
          List<TrackedItem>
        >
    with $Provider<List<TrackedItem>> {
  /// The titles the reader marked, in the order they arranged them.
  ///
  /// Read off the library rather than fetched: it is the same list, already loaded, and a
  /// second call would only be a second chance to disagree with itself.
  FavouriteEntriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favouriteEntriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favouriteEntriesHash();

  @$internal
  @override
  $ProviderElement<List<TrackedItem>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<TrackedItem> create(Ref ref) {
    return favouriteEntries(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TrackedItem> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TrackedItem>>(value),
    );
  }
}

String _$favouriteEntriesHash() => r'781ef5864d09e50ec7a881b1c81098f259dfcc33';
