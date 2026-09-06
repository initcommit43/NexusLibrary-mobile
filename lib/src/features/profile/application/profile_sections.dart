import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../activity/data/activity_api.dart';
import '../../activity/domain/activity_day.dart';
import '../../library/application/library_controller.dart';
import '../../library/domain/tracked_item.dart';
import '../../settings/data/settings_api.dart';
import '../../settings/domain/profile_banner.dart';

part 'profile_sections.g.dart';

/// How far back the map on the profile reaches. Half a year is what fits a phone's width at
/// a square a thumb can still tell apart.
const int profileHistoryWeeks = 26;

/// The image at the head of the profile, or null for a reader who never chose one.
@riverpod
Future<ProfileBanner?> profileBanner(Ref ref) =>
    ref.watch(settingsApiProvider).profileBanner();

/// The days behind today that saw anything, for the map.
@riverpod
Future<List<ActivityDay>> activityHistory(Ref ref) =>
    ref.watch(activityApiProvider).history(weeks: profileHistoryWeeks);

/// The titles the reader marked, in the order they arranged them.
///
/// Read off the library rather than fetched: it is the same list, already loaded, and a
/// second call would only be a second chance to disagree with itself.
@riverpod
List<TrackedItem> favouriteEntries(Ref ref) {
  final library = ref.watch(libraryProvider).value ?? const <TrackedItem>[];
  final favourites = library.where((entry) => entry.isFavourite).toList();

  // Unranked ones fall to the end rather than to the front, where a null would sort them.
  favourites.sort((a, b) {
    final left = a.favouriteRank;
    final right = b.favouriteRank;
    if (left == null && right == null) return a.title.compareTo(b.title);
    if (left == null) return 1;
    if (right == null) return -1;
    return left.compareTo(right);
  });
  return favourites;
}
