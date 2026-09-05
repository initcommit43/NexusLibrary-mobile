import '../../../core/domain/media_type.dart';
import '../../../core/domain/progress_unit.dart';
import '../../../core/domain/tracking_status.dart';
import '../../home/domain/nexus_module.dart';
import 'tracked_item.dart';

/// The shelves the library offers, in the order they are shown.
///
/// Null leads: everything, whatever state it is in. After it come the shelves in the order a
/// reader reaches for them, and the one they are partway through goes last — the home page
/// already leads with what they are watching, so the library is usually opened for one of the
/// others.
const List<TrackingStatus?> libraryShelves = <TrackingStatus?>[
  null,
  TrackingStatus.planning,
  TrackingStatus.completed,
  TrackingStatus.paused,
  TrackingStatus.dropped,
  TrackingStatus.inProgress,
];

/// What a shelf is called on its filter chip.
///
/// The planning shelf is the one place this parts company with [statusLabel]. A chip row is
/// read at a glance and has no room for "Plan to watch" beside five others, so it is shortened
/// and left medium-neutral. Everywhere with room for the sentence still says it in full.
String shelfLabel(MediaType? mediaType, TrackingStatus? status) => switch (status) {
  null => 'All',
  TrackingStatus.planning => 'Planned',
  _ => statusLabel(mediaType, status),
};

/// The entries a shelf holds, newest activity first.
///
/// A shelf is always scoped to one medium: a module holding anime and manga shows them on
/// separate shelves, because "12 watching" that silently counts chapters is a lie.
List<TrackedItem> shelfContents(
  List<TrackedItem> library,
  MediaType mediaType,
  TrackingStatus? status, {
  String query = '',
}) {
  // Matched on the title alone, and loosely. Someone typing into their own library is
  // looking for a shelf they can already picture, not running a query.
  final asked = query.trim().toLowerCase();

  final held = library
      .where((entry) => entry.mediaType == mediaType)
      .where((entry) => status == null || entry.status == status)
      .where((entry) => asked.isEmpty || entry.title.toLowerCase().contains(asked))
      .toList();

  // Recency beats the alphabet here: a library is a working list, and what was touched last
  // is what is most likely wanted again.
  held.sort((a, b) {
    final left = b.lastActivityAt ?? b.updatedAt;
    final right = a.lastActivityAt ?? a.updatedAt;
    if (left == null && right == null) return a.title.compareTo(b.title);
    if (left == null) return -1;
    if (right == null) return 1;
    return left.compareTo(right);
  });
  return held;
}

/// How many sit on each shelf, so a chip can carry its own count.
Map<TrackingStatus?, int> shelfCounts(List<TrackedItem> library, MediaType mediaType) {
  return <TrackingStatus?, int>{
    for (final status in libraryShelves)
      status: shelfContents(library, mediaType, status).length,
  };
}

/// The line under a cover in the library: how far through it the reader is.
///
/// Not the same question the home page asks. Home says when the next episode lands; a library
/// card says where they left off, which is what makes one worth opening again.
String progressLine(TrackedItem entry) {
  final current = entry.progressCurrent;
  if (current == null) return statusLabel(entry.mediaType, entry.status);

  if (entry.progressUnit == ProgressUnit.minutes) {
    return '${(current / 60).round()} h';
  }

  final noun = switch (entry.progressUnit) {
    ProgressUnit.chapters => 'Ch',
    ProgressUnit.pages => 'Page',
    _ => 'Ep',
  };
  final max = entry.progressMax;
  return max == null ? '$noun $current' : '$noun $current of $max';
}
