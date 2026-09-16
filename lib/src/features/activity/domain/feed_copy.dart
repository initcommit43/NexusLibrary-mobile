import '../../../core/domain/activity_type.dart';
import '../../../core/domain/notification_type.dart';
import '../../../core/domain/tracking_status.dart';
import '../../home/domain/nexus_module.dart';
import '../../notifications/domain/notification_item.dart';
import 'activity_event.dart';

/// How a feed row is said out loud.
///
/// Kept here rather than in the widgets so the notifications tab and the activity tab cannot
/// describe the same event in two voices — which is how "Watched episode 7" and
/// "Progress 6 → 7" end up on one screen.

const List<String> _months = <String>[
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// Ratings are stored out of a hundred and shown on the ten-point scale the input uses.
const int _ratingScale = 10;

String _plural(int count, String one, String many) => '$count ${count == 1 ? one : many}';

/// What a notification is telling the reader.
///
/// The episode number rides in the payload rather than the row, so it is read defensively:
/// the shape belongs to whichever module wrote it.
String notificationMessage(NotificationItem item) {
  return switch (item.type) {
    NotificationType.episodeAired => switch (item.payload['episode']) {
      final int episode => 'Episode $episode aired',
      _ => 'A new episode aired',
    },
    NotificationType.titleAdded => 'New season added',
    NotificationType.unknown => 'Something happened',
  };
}

/// What a row calls itself where there is no title to name.
String runTitle(ActivityEvent event) {
  final provider = switch (event.payload['provider']) {
    final String named => named,
    _ => 'a provider',
  };
  return event.type == ActivityType.imported
      ? 'Imported from $provider'
      : '$provider sync';
}

/// The line under the title: what actually happened, in the module's own words.
String describeActivity(ActivityEvent event) {
  if (event.type.isRun) {
    final added = _intAt(event.payload, 'added') ?? 0;
    final advanced = _intAt(event.payload, 'advanced') ?? 0;
    return <String>[
      if (added > 0) '${_plural(added, 'title', 'titles')} in',
      if (advanced > 0) '${_plural(advanced, 'title', 'titles')} on',
    ].join(', ');
  }

  // An imported event is said in the words the provider said it in — "watched episode 5",
  // "read chapter 12". Mapping those onto this app's vocabulary would lose what they record:
  // a chapter read on a Tuesday is not a status change.
  if (event.type == ActivityType.external) {
    final said = <String>[
      ?_stringAt(event.payload, 'status'),
      ?_stringAt(event.payload, 'progress'),
    ].join(' ');
    return said.isEmpty ? '' : said[0].toUpperCase() + said.substring(1);
  }

  final from = event.payload['from'];
  final to = event.payload['to'];

  return switch (event.type) {
    ActivityType.added =>
      'Added to ${_status(event, event.payload['status']) ?? 'your library'}',
    ActivityType.statusChange => from == null
        ? _statusReached(event, to)
        : '${_status(event, from) ?? from} → ${_status(event, to) ?? to}',
    ActivityType.rated => switch (_asInt(to)) {
      final int score => 'Rated ${score / _ratingScale}',
      _ => 'Rated',
    },
    ActivityType.progress => _stringAt(event.payload, 'unit') == 'MINUTES'
        ? 'Played ${((_asInt(to) ?? 0) / 60).toStringAsFixed(1)} hours'
        : 'Progress ${from ?? 0} → $to',
    ActivityType.reviewed => 'Wrote a review',
    _ => '',
  };
}

/// A status reached with nothing before it, said as something the reader did rather than as a
/// place the entry was moved to: "Completed", not "Moved to Completed".
String _statusReached(ActivityEvent event, Object? raw) {
  final status = TrackingStatus.values.where((status) => status.wire == raw).firstOrNull;
  final type = moduleMediaTypeFor(event.mediaType);
  return switch (status) {
    TrackingStatus.planning =>
      type == null ? 'Planned' : type.planningVerb.replaceFirst('Plan', 'Planned'),
    TrackingStatus.inProgress =>
      type == null ? 'Started' : 'Started ${type.inProgressVerb.toLowerCase()}',
    TrackingStatus.completed => 'Completed',
    TrackingStatus.paused => 'Put on hold',
    TrackingStatus.dropped => 'Dropped',
    TrackingStatus.unknown || null => 'Moved to $raw',
  };
}

/// A stored status name in the wording of the medium it belongs to, or null where the payload
/// carries something this build does not recognise.
String? _status(ActivityEvent event, Object? raw) {
  if (raw is! String) return null;
  for (final status in TrackingStatus.values) {
    if (status.wire == raw) return statusLabel(event.mediaType, status);
  }
  return null;
}

int? _asInt(Object? value) => switch (value) {
  final int number => number,
  final String text => int.tryParse(text),
  _ => null,
};

int? _intAt(Map<String, dynamic> payload, String key) => _asInt(payload[key]);

String? _stringAt(Map<String, dynamic> payload, String key) =>
    payload[key] is String ? payload[key] as String : null;

/// How long ago, short enough to sit at the end of a row.
String relativeAge(DateTime when, {DateTime? now}) {
  final elapsed = (now ?? DateTime.now()).difference(when);
  if (elapsed.inMinutes < 1) return 'now';
  if (elapsed.inMinutes < 60) return '${elapsed.inMinutes}m';
  if (elapsed.inHours < 24) return '${elapsed.inHours}h';
  return '${elapsed.inDays}d';
}

/// The time of day a row happened, for a list already grouped by date.
String clockTime(DateTime when) =>
    '${when.hour.toString().padLeft(2, '0')}:${when.minute.toString().padLeft(2, '0')}';

/// What a day of the feed is headed with.
String dayLabel(DateTime day, {DateTime? now}) {
  final today = _midnight(now ?? DateTime.now());
  final difference = today.difference(_midnight(day)).inDays;
  if (difference == 0) return 'Today';
  if (difference == 1) return 'Yesterday';
  return '${day.day} ${_months[day.month - 1]}';
}

DateTime _midnight(DateTime when) => DateTime(when.year, when.month, when.day);

/// One day of the feed, and what happened on it.
typedef ActivityGroup = ({DateTime day, List<ActivityEvent> events});

/// Splits the feed into days, keeping the order the server sent — newest first, and newest
/// first within each day.
List<ActivityGroup> groupByDay(List<ActivityEvent> events) {
  final groups = <ActivityGroup>[];
  for (final event in events) {
    final day = _midnight(event.createdAt);
    if (groups.isNotEmpty && groups.last.day == day) {
      groups.last.events.add(event);
    } else {
      groups.add((day: day, events: <ActivityEvent>[event]));
    }
  }
  return groups;
}
