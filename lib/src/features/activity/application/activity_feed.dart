import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_type.dart';
import '../data/activity_api.dart';
import '../domain/activity_day.dart';
import '../domain/activity_event.dart';

part 'activity_feed.g.dart';

/// What the reader has done, newest first.
@riverpod
class ActivityFeed extends _$ActivityFeed {
  @override
  Future<List<ActivityEvent>> build() => ref.watch(activityApiProvider).feed();

  /// Drops one row. The entry it was about is untouched — this forgets the event, not the
  /// thing that caused it.
  Future<void> forget(String activityId) async {
    await ref.read(activityApiProvider).forget(activityId);
    final current = state.value;
    if (current == null) {
      ref.invalidateSelf();
      return;
    }
    state = AsyncData<List<ActivityEvent>>(
      current.where((event) => event.id != activityId).toList(),
    );
  }
}

/// The activity map behind a profile. Separate from the feed because it answers a different
/// question over a much longer window, and a profile draws both.
@riverpod
Future<List<ActivityDay>> activityHistory(
  Ref ref,
  int weeks, [
  List<MediaType> mediaTypes = const <MediaType>[],
]) => ref.watch(activityApiProvider).history(weeks: weeks, mediaTypes: mediaTypes);
