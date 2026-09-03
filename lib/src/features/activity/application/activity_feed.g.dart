// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_feed.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the reader has done, newest first.

@ProviderFor(ActivityFeed)
final activityFeedProvider = ActivityFeedProvider._();

/// What the reader has done, newest first.
final class ActivityFeedProvider
    extends $AsyncNotifierProvider<ActivityFeed, List<ActivityEvent>> {
  /// What the reader has done, newest first.
  ActivityFeedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activityFeedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activityFeedHash();

  @$internal
  @override
  ActivityFeed create() => ActivityFeed();
}

String _$activityFeedHash() => r'849f6015875badca7aa84b9bc326a9f28b2723dd';

/// What the reader has done, newest first.

abstract class _$ActivityFeed extends $AsyncNotifier<List<ActivityEvent>> {
  FutureOr<List<ActivityEvent>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<ActivityEvent>>, List<ActivityEvent>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<ActivityEvent>>, List<ActivityEvent>>,
              AsyncValue<List<ActivityEvent>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The activity map behind a profile. Separate from the feed because it answers a different
/// question over a much longer window, and a profile draws both.

@ProviderFor(activityHistory)
final activityHistoryProvider = ActivityHistoryFamily._();

/// The activity map behind a profile. Separate from the feed because it answers a different
/// question over a much longer window, and a profile draws both.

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
  /// The activity map behind a profile. Separate from the feed because it answers a different
  /// question over a much longer window, and a profile draws both.
  ActivityHistoryProvider._({
    required ActivityHistoryFamily super.from,
    required (int, List<MediaType>) super.argument,
  }) : super(
         retry: null,
         name: r'activityHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$activityHistoryHash();

  @override
  String toString() {
    return r'activityHistoryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<ActivityDay>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ActivityDay>> create(Ref ref) {
    final argument = this.argument as (int, List<MediaType>);
    return activityHistory(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ActivityHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$activityHistoryHash() => r'255f24be3aaf96a8218bc3aa932c1602a80527bc';

/// The activity map behind a profile. Separate from the feed because it answers a different
/// question over a much longer window, and a profile draws both.

final class ActivityHistoryFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<ActivityDay>>,
          (int, List<MediaType>)
        > {
  ActivityHistoryFamily._()
    : super(
        retry: null,
        name: r'activityHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The activity map behind a profile. Separate from the feed because it answers a different
  /// question over a much longer window, and a profile draws both.

  ActivityHistoryProvider call(
    int weeks, [
    List<MediaType> mediaTypes = const [],
  ]) => ActivityHistoryProvider._(argument: (weeks, mediaTypes), from: this);

  @override
  String toString() => r'activityHistoryProvider';
}
