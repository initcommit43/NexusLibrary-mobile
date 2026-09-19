import '../../../core/domain/media_type.dart';
import '../../../core/domain/progress_unit.dart';
import '../../../core/domain/source.dart';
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
    required this.source,
    required this.externalId,
    required this.title,
    required this.caption,
    this.coverUrl,
    this.progress,
    this.showsStatus = true,
  });

  /// Unique within a shelf; an entry id where there is one, otherwise the external id.
  final String key;

  /// The catalogue identity, which is what the cover's status badge is looked up by.
  final Source source;
  final String externalId;

  final String title;

  /// The line under the title — a countdown, a progress figure, a year.
  final String caption;

  final String? coverUrl;

  /// What the footer steps and shows. Only a title the reader is partway through has one; a
  /// catalogue cover has nothing to count.
  final PosterProgress? progress;

  /// Whether the cover wears the reader's status badge. Off where the shelf already says it:
  /// everything on Airing and Watching is in progress, so a play glyph on each repeats the
  /// heading.
  final bool showsStatus;
}

/// One entry's progress, as a home card's footer needs it.
class PosterProgress {
  const PosterProgress({
    required this.entryId,
    required this.current,
    this.max,
    this.unit,
  });

  factory PosterProgress.of(TrackedItem entry) => PosterProgress(
    entryId: entry.id,
    current: entry.progressCurrent ?? 0,
    max: entry.progressMax,
    unit: entry.progressUnit,
  );

  final int entryId;
  final int current;
  final int? max;
  final ProgressUnit? unit;

  /// Whether the footer offers a step, and what it calls one — "Ep" or "Ch", or null.
  ///
  /// The web's rule: only units a reader finishes one at a time step, since nobody adds a
  /// single page or a single minute, and never past a known end.
  String? get stepLabel {
    if (max != null && current >= max!) return null;
    return switch (unit) {
      ProgressUnit.episodes => 'Ep',
      ProgressUnit.chapters => 'Ch',
      _ => null,
    };
  }

  /// "22/28", or "22" with no known end. Playtime is stored in minutes but read in whole
  /// hours, "191 h", rounded as the web's `progressSummary` rounds it so the two agree.
  String get figure {
    if (unit == ProgressUnit.minutes) return '${(current / 60).round()} h';
    return max == null ? '$current' : '$current/$max';
  }
}

/// One row on the home page.
class HomeShelf {
  const HomeShelf({
    required this.key,
    required this.label,
    required this.posters,
    this.mediaType,
    this.wraps = false,
  });

  final String key;
  final String label;
  final List<HomePoster> posters;

  /// Set on a catalogue row, whose whole length can be asked for by [key]. Null on the
  /// reader's own shelves: those are their library, and the way through is the library.
  final MediaType? mediaType;

  /// Laid out as a grid showing every title rather than a sideways carousel. The reader's own
  /// shelves wrap: what they are partway through is the point of the page, and a title cut
  /// off past the edge is one they would have to go looking for.
  final bool wraps;

  /// A shelf's cards all carry a footer or none do, which is what keeps them one size.
  bool get hasFooters => posters.any((poster) => poster.progress != null);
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
