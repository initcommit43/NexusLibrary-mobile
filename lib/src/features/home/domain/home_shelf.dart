import '../../../core/domain/progress_unit.dart';
import '../../catalog/domain/search_result.dart';
import '../../library/domain/tracked_item.dart';

/// One cover on a home shelf, already reduced to what the card draws.
///
/// The card is deliberately given strings rather than an entry: an airing row and a catalogue
/// row caption the same cover differently, and that decision belongs here rather than in a
/// widget branching on where it was called from.
class HomePoster {
  const HomePoster({
    required this.key,
    required this.title,
    required this.caption,
    this.coverUrl,
  });

  /// Unique within a shelf; an entry id where there is one, otherwise the external id.
  final String key;

  final String title;

  /// The line under the title — a countdown, a progress figure, a year.
  final String caption;

  final String? coverUrl;
}

/// One row on the home page.
class HomeShelf {
  const HomeShelf({required this.key, required this.label, required this.posters});

  final String key;
  final String label;
  final List<HomePoster> posters;
}

/// When the next episode lands, in the words the design uses.
///
/// The web writes this compactly — "3d 4h" — because it sits in a dense grid. A phone card has
/// one line and room to say it plainly, so this reads as "3 hours" and the caller puts "in"
/// in front of it. Null once the time has passed, which only means the copy has not caught up.
String? airingCountdown(DateTime airingAt, {DateTime? now}) {
  final left = airingAt.difference(now ?? DateTime.now());
  if (left.isNegative || left == Duration.zero) return null;

  if (left.inHours < 1) return _plural(left.inMinutes, 'minute');
  if (left.inDays < 1) return _plural(left.inHours, 'hour');
  return _plural(left.inDays, 'day');
}

String _plural(int count, String noun) => '$count $noun${count == 1 ? '' : 's'}';

/// What an entry's `metadata.nextEpisode` says, or null where nothing is airing.
///
/// Read defensively rather than modelled: the shape belongs to the module, and an installed
/// build cannot be corrected when a module changes what it carries.
({int episode, DateTime airingAt})? nextEpisodeOf(TrackedItem entry) {
  final next = entry.metadata['nextEpisode'];
  if (next is! Map) return null;

  final episode = next['episode'];
  final airingAt = next['airingAt'];
  if (episode is! int || airingAt is! int) return null;

  // Seconds since the epoch, as the adapter stores it.
  return (episode: episode, airingAt: DateTime.fromMillisecondsSinceEpoch(airingAt * 1000));
}

/// "Ep 10 in 3 hours", or "Ep 10 out now" once the time has passed.
String airingCaption(int episode, DateTime airingAt, {DateTime? now}) {
  final left = airingCountdown(airingAt, now: now);
  return left == null ? 'Ep $episode out now' : 'Ep $episode in $left';
}

/// How far through a title the reader is, named by what the number counts.
///
/// Playtime is the odd one out: nobody reads a game's progress as minutes, so it is shown in
/// hours and has no total to be out of.
String? progressCaption(TrackedItem entry) {
  final current = entry.progressCurrent;
  if (current == null) return null;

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

/// The year, and however much of a length the source happened to know.
///
/// Facets are untyped on purpose — a shelf fills in whatever its source carries — so anything
/// unexpected is dropped rather than guessed at.
String catalogueCaption(SearchResult result) {
  final parts = <String>[
    if (result.releaseDate != null) '${result.releaseDate!.year}',
    ?_length(result.facets),
  ];
  return parts.join(' · ');
}

String? _length(Map<String, dynamic> facets) {
  final episodes = facets['episodes'];
  if (episodes is int) return '$episodes eps';
  final chapters = facets['chapters'];
  if (chapters is int) return '$chapters ch';
  return null;
}
