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
    this.entryId,
    this.rating,
    this.progress,
    this.showsStatus = true,
    this.marksWatched = false,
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

  /// The reader's entry, where this is one of their own titles. What a footer with nothing to
  /// count still needs: a film is marked watched against its entry.
  final int? entryId;

  /// The reader's score, shown only where there is no progress to put on that line instead.
  /// A film has no unit and nothing to count, so its own rating is the useful thing to say.
  final int? rating;

  /// What the footer steps and shows. Only a title the reader is partway through has one; a
  /// catalogue cover has nothing to count.
  final PosterProgress? progress;

  /// Whether the cover wears the reader's status badge. Off where the shelf already says it:
  /// everything on Airing and Watching is in progress, so a play glyph on each repeats the
  /// heading.
  final bool showsStatus;

  /// Whether the footer offers "Watched". Only a film earns it: a game or a book can also
  /// have nothing to count, and "Watched" under either is simply the wrong word.
  final bool marksWatched;
}

/// One entry's progress, as a home card's footer needs it.
class PosterProgress {
  const PosterProgress({
    required this.entryId,
    required this.current,
    this.max,
    this.unit,
  });

  /// The progress a card can draw, or null where there is none to draw.
  ///
  /// A film has no unit at all, because nobody counts a film in anything. There is no figure
  /// to print and no step to offer, and a nought in that place would claim the reader is
  /// nought minutes into it.
  static PosterProgress? of(TrackedItem entry) => entry.progressUnit == null
      ? null
      : PosterProgress(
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
    this.twoRows = false,
  });

  final String key;
  final String label;
  final List<HomePoster> posters;

  /// Set on a catalogue row, whose whole length can be asked for by [key]. Null on the
  /// reader's own shelves: those are their library, and the way through is the library.
  final MediaType? mediaType;

  /// Two rows deep rather than one. Only the page's lead shelf is, and only when it is the
  /// reader's own: it answers what the page is opened for, and earns the room.
  final bool twoRows;

  HomeShelf asTwoRows() =>
      HomeShelf(key: key, label: label, posters: posters, mediaType: mediaType, twoRows: true);

  /// A shelf's cards all carry a footer or none do, which is what keeps them one size.
  /// The "Watched" mark is a footer too, and the row is sized from this before it builds.
  bool get hasFooters => posters.any(
    (poster) => poster.progress != null || (poster.marksWatched && poster.entryId != null),
  );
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

/// What an entry's next episode is, or null where nothing is airing.
///
/// Two keys, because two modules count episodes differently. Anime numbers them straight
/// through a series, so `nextEpisode` carries the number alone; a show numbers them inside a
/// season, and `nextSeasonEpisode` carries both.
///
/// Read defensively rather than modelled: the shape belongs to the module, and an installed
/// build cannot be corrected when a module changes what it carries.
({int? season, int episode, DateTime airingAt, bool precise})? nextEpisodeOf(TrackedItem entry) =>
    _airingFrom(entry.metadata['nextEpisode'], precise: true) ??
    _airingFrom(entry.metadata['nextSeasonEpisode'], precise: false);

({int? season, int episode, DateTime airingAt, bool precise})? _airingFrom(
  Object? raw, {
  required bool precise,
}) {
  if (raw is! Map) return null;

  final episode = raw['episode'];
  final airingAt = raw['airingAt'];
  if (episode is! int || airingAt is! int) return null;

  final season = raw['season'];
  // Seconds since the epoch, as the adapter stores it.
  return (
    season: season is int ? season : null,
    episode: episode,
    airingAt: DateTime.fromMillisecondsSinceEpoch(airingAt * 1000),
    precise: precise,
  );
}

/// "Ep 10 in 3 hours", or "Ep 10 out now" once the time has passed.
///
/// A show names its season as well — "S2 E8" — because the eighth episode of a show means
/// nothing on its own, where an anime's numbering runs through the whole series.
///
/// [precise] is whether the source knows the hour. AniList gives an exact airing time and can
/// be counted down to the minute; TMDB gives a date, which the adapter pins to a morning hour
/// so it has something to store. Counting that down in hours would be inventing a broadcast
/// time nobody published, so a dated episode counts in whole days and says no more.
String airingCaption(
  int episode,
  DateTime airingAt, {
  int? season,
  bool precise = true,
  DateTime? now,
}) {
  final number = season == null ? 'Ep $episode' : 'S$season E$episode';

  if (!precise) {
    final days = _daysUntil(airingAt, now);
    if (days == null) return '$number out now';
    return days == 0 ? '$number today' : '$number in ${_plural(days, 'day')}';
  }

  final left = airingCountdown(airingAt, now: now);
  return left == null ? '$number out now' : '$number in $left';
}

/// Whole days between two dates, or null once the date has passed. Compared as dates rather
/// than as a duration: something airing tonight is airing today, not in nought days.
int? _daysUntil(DateTime airingAt, DateTime? now) {
  final from = (now ?? DateTime.now()).toUtc();
  final at = airingAt.toUtc();
  final days = DateTime.utc(at.year, at.month, at.day)
      .difference(DateTime.utc(from.year, from.month, from.day))
      .inDays;
  return days < 0 ? null : days;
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
