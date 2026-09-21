import '../../../core/domain/media_type.dart';
import '../../home/domain/home_shelf.dart';
import 'detail_json.dart';
import 'detail_view.dart';
import 'media_detail.dart';

// The facts about a title, reduced to what the detail page prints. A port of the web's
// `MediaFacts.tsx`, split by where each fact sits on a phone: the few that change or compare
// run along the stats strip, and the rest are rows under Information.

/// One value in an Information row, and the studio it leads to if it leads anywhere.
class FactValue {
  const FactValue(this.label, {this.studioId});

  final String label;
  final String? studioId;
}

/// One Information row.
class InfoFact {
  const InfoFact(this.label, this.values, {this.expandable = false});

  final String label;
  final List<FactValue> values;

  /// Whether the row opens to show every value on its own line. Lists and titles do; a count
  /// or a date is already all there is to say.
  final bool expandable;

  /// What the closed row shows beside its label.
  String get summary => values.map((value) => value.label).join(', ');
}

/// A figure on the stats strip.
class HeadlineStat {
  const HeadlineStat(this.label, this.value);

  final String label;
  final String value;
}

enum RankingKind { rated, popular }

class Ranking {
  const Ranking(this.kind, this.text);

  final RankingKind kind;

  /// "#3 Highest rated all time", "#1 Most popular Spring 2026".
  final String text;
}

Map<String, dynamic> detailOf(MediaDetail media) => readRecord(media.metadata['detail']);

/// "TV", "Movie": the format under the title, where the source names one.
String? formatOf(MediaDetail media) => formatLabel(media.metadata['format']);

/// AniList writes synopses in HTML and pads them with blank lines it does not mean.
String? synopsisOf(MediaDetail media) {
  final html = readText(media.metadata['summary']);
  if (html == null) return null;
  return html
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp('<[^>]+>'), '')
      .replaceAll('&quot;', '"')
      .replaceAll(RegExp('&#0?39;'), "'")
      .replaceAll('&amp;', '&')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

/// The Information rows, in the order the design lists them. A row appears only when the
/// source actually knows the answer, so a manga is not padded out with empty episode counts.
List<InfoFact> infoFacts(MediaDetail media) {
  final meta = media.metadata;
  final detail = detailOf(media);
  final titles = readRecord(detail['title']);

  InfoFact? plain(String label, String? value) =>
      value == null ? null : InfoFact(label, <FactValue>[FactValue(value)]);

  InfoFact? listed(String label, List<FactValue> values) =>
      values.isEmpty ? null : InfoFact(label, values, expandable: true);

  InfoFact? title(String label, Object? value) => switch (readText(value)) {
    final text? => InfoFact(label, <FactValue>[FactValue(text)], expandable: true),
    null => null,
  };

  final studios = _companies(detail, main: true);

  // Open Library knows a first-publication year and no finer, so the adapter dates a book to
  // that January to give a shelf something to sort by. The day is invented, and a detail page
  // that prints "Jan 1, 1965" states it as a fact. A book says the year instead.
  final published =
      readFact(detail['firstPublished']) ??
      (media.mediaType == MediaType.book && media.releaseDate != null
          ? '${media.releaseDate!.year}'
          : null);

  // And never twice: where the year is already printed above, the start date adds nothing.
  final startDate = media.releaseDate;
  final startsElsewhere =
      startDate != null && published != null && published.contains('${startDate.year}');

  return <InfoFact>[
    ?listed('Genres', _plainValues(meta['genres'])),
    ?plain('Episodes', readFact(meta['episodes'])),
    ?plain('Chapters', readFact(meta['chapters'])),
    ?plain('Volumes', readFact(meta['volumes'])),
    ?plain('Duration', _minutes(detail['duration'])),
    ?plain('Runtime', _minutes(meta['runtimeMinutes'] ?? detail['runtime'])),
    ?plain('Seasons', readFact(meta['seasons'])),
    ?plain('Pages', readFact(meta['pageCount'])),
    ?plain('First published', published),
    ?plain(
      'Start date',
      startDate == null || startsElsewhere ? null : shortDate(startDate),
    ),
    ?plain('Season', _season(detail)),
    // Studios come from the detail when it is loaded, since only there are they split by role
    // and carry the id their own page needs.
    ?listed('Studios', studios.isNotEmpty ? studios : _plainValues(meta['studios'])),
    ?listed('Producers', _companies(detail, main: false)),
    ?listed('Authors', _plainValues(meta['authors'])),
    ?listed('Networks', _plainValues(detail['networks'])),
    ?listed('Platforms', _plainValues(meta['platforms'])),
    ?plain('Source', titleCase(detail['source'])),
    ?plain('Hashtag', readText(detail['hashtag'])),
    ?plain('Budget', _money(detail['budget'])),
    ?plain('Box office', _money(detail['revenue'])),
    ?title('Romaji', titles['romaji']),
    ?title('English', titles['english']),
    ?title('Native', titles['native']),
  ];
}

/// The figures along the strip under the status button.
///
/// The airing countdown leads because it is the one that changes by the hour. A source that
/// reports its own ratings rather than AniList's scores puts those here instead.
List<HeadlineStat> headlineStats(MediaDetail media, MediaDetailView view, {DateTime? now}) {
  final meta = media.metadata;
  final detail = detailOf(media);
  final next = _nextEpisode(detail['nextAiringEpisode'], precise: true) ??
      _nextEpisode(meta['nextEpisode'], precise: true) ??
      _nextEpisode(meta['nextSeasonEpisode'], precise: false);
  // Past its time is past its time whether the source knew the hour or only the day.
  final gone = next != null && next.airingAt.isBefore(now ?? DateTime.now());

  String? percent(Object? value) => value is num ? '${value.round()}%' : null;
  String? count(Object? value) => value is num ? groupThousands(value) : null;

  final average = percent(meta['externalRating']);
  // The count belongs to the last score a source reports, which is the one about its own
  // audience: IGDB lists critics and then players, and everyone else lists only their readers.
  final ratings = view.scores.isEmpty ? null : view.scores.last.count;

  return <HeadlineStat>[
    if (next != null && !gone)
      HeadlineStat(
        'Airing',
        airingCaption(
          next.episode,
          next.airingAt,
          season: next.season,
          precise: next.precise,
          now: now,
        ),
      ),
    if (average != null) HeadlineStat('Average score', average),
    if (percent(detail['meanScore']) case final value?) HeadlineStat('Mean score', value),
    if (count(detail['popularity']) case final value?) HeadlineStat('Popularity', value),
    if (count(detail['favourites']) case final value?) HeadlineStat('Favourites', value),
    // A source that reports a single score of its own is reporting the figure the average was
    // made from — TMDB and Open Library both do — and printing it twice under two labels says
    // nothing the once did not.
    for (final score in view.scores)
      if (score.value != average) HeadlineStat(score.label, score.value),
    if (ratings != null) HeadlineStat('Ratings', groupThousands(ratings)),
  ];
}

/// AniList's rankings, assembled from their parts the way AniList itself words them.
List<Ranking> rankingsOf(MediaDetail media) => <Ranking>[
  for (final raw in readList(detailOf(media)['rankings'])) ?_ranking(readRecord(raw)),
];

Ranking? _ranking(Map<String, dynamic> ranking) {
  final rank = ranking['rank'];
  final context = readText(ranking['context']);
  if (rank is! int || context == null) return null;

  final kind = switch (ranking['type']) {
    'RATED' => RankingKind.rated,
    'POPULAR' => RankingKind.popular,
    _ => null,
  };
  if (kind == null) return null;

  final when = ranking['allTime'] == true
      ? ''
      : <String>[?titleCase(ranking['season']), ?readFact(ranking['year'])].join(' ');
  final worded = context[0].toUpperCase() + context.substring(1);
  return Ranking(kind, '#$rank $worded${when.isEmpty ? '' : ' $when'}');
}

/// "Official Site (JP)": the site, and which audience it is for where the source says.
String linkLabel(ExternalLink link) {
  final language = link.language;
  if (language == null) return link.site;
  return '${link.site} (${_languageCodes[language] ?? language})';
}

const Map<String, String> _languageCodes = <String, String>{
  'Japanese': 'JP',
  'English': 'EN',
  'Chinese': 'ZH',
  'Korean': 'KO',
  'French': 'FR',
  'German': 'DE',
  'Spanish': 'ES',
  'Portuguese': 'PT',
  'Italian': 'IT',
  'Russian': 'RU',
};

/// "Prequel · TV", "Source · Novel".
String relationCaption(RelatedTitle related) =>
    <String>[related.relation, ?formatLabel(related.format)].join(' · ');

/// The order a series reads in: what it came from, what came before and after, what was made
/// alongside it, and last what merely shares a face. Mirrors the web's `RELATION_ORDER`.
const List<String> _relationOrder = <String>[
  'source',
  'adaptation',
  'parent',
  'prequel',
  'sequel',
  'alternative',
  'side story',
  'spin off',
  'summary',
  'compilation',
  'contains',
  'dlc',
  'expansion',
  'character',
  'related',
  'other',
];

/// The relations a title's own page shows, in reading order.
///
/// A long-running series drags a dozen printed spin-offs behind it, none of which someone on
/// the anime page came to find. Its own side is shown, and the other side only where the two
/// actually join — the book it came from, the series made of it. The web keeps the rest behind
/// a "show all"; nothing on the phone draws one yet.
List<RelatedTitle> relatedForPage(List<RelatedTitle> relations, MediaType mediaType) {
  // Only AniList tags a relation with the side it sits on, and only anime and manga have two
  // sides to sit between. Every other source leaves it null, so nothing there is filtered.
  final ownSide = switch (mediaType) {
    MediaType.anime => 'ANIME',
    MediaType.manga => 'MANGA',
    _ => null,
  };
  const crossing = <String>{'source', 'adaptation'};

  int rankOf(RelatedTitle related) {
    final found = _relationOrder.indexOf(related.relation.toLowerCase());
    return found == -1 ? _relationOrder.length : found;
  }

  final kept = relations
      .where(
        (related) =>
            ownSide == null ||
            related.type == null ||
            related.type == ownSide ||
            crossing.contains(related.relation.toLowerCase()),
      )
      .toList();

  // By kind first, and oldest first inside it, so a run of side stories still reads in order.
  kept.sort((a, b) {
    final kind = rankOf(a) - rankOf(b);
    if (kind != 0) return kind;
    if (a.year == null) return b.year != null ? 1 : a.title.compareTo(b.title);
    if (b.year == null) return -1;
    final byYear = a.year! - b.year!;
    return byYear != 0 ? byYear : a.title.compareTo(b.title);
  });
  return kept;
}

/// What the credits are called, which is not the same word in every medium.
String creditsLabel(MediaType mediaType) => switch (mediaType) {
  MediaType.game => 'Made by',
  MediaType.movie || MediaType.show => 'Crew',
  _ => 'Staff',
};

List<FactValue> _plainValues(Object? value) => <FactValue>[
  for (final text in readStrings(value)) FactValue(text),
];

/// The companies behind a title, split the way the source splits them: the studio that made it
/// and the producers who paid for it are different credits.
List<FactValue> _companies(Map<String, dynamic> detail, {required bool main}) => <FactValue>[
  for (final raw in readList(readRecord(detail['studios'])['edges']))
    if (((readRecord(raw)['isMain'] == true) == main) &&
        readText(readRecord(readRecord(raw)['node'])['name']) != null)
      FactValue(
        readText(readRecord(readRecord(raw)['node'])['name'])!,
        studioId: readId(readRecord(readRecord(raw)['node'])['id']),
      ),
];

String? _minutes(Object? value) => switch (readFact(value)) {
  final minutes? => '$minutes min',
  null => null,
};

/// "Spring 2026", from AniList's separate season and year.
String? _season(Map<String, dynamic> detail) {
  final year = readFact(detail['seasonYear']);
  final name = titleCase(detail['season']);
  if (name == null) return year;
  return year == null ? name : '$name $year';
}

/// TMDB reports money in whole US dollars whatever the film's own currency was.
String? _money(Object? value) => value is num && value > 0 ? '\$${groupThousands(value)}' : null;

({int? season, int episode, DateTime airingAt, bool precise})? _nextEpisode(
  Object? raw, {
  required bool precise,
}) {
  final next = readRecord(raw);
  final episode = next['episode'];
  final airingAt = next['airingAt'];
  if (episode is! int || airingAt is! int) return null;
  final season = next['season'];
  return (
    season: season is int ? season : null,
    episode: episode,
    airingAt: DateTime.fromMillisecondsSinceEpoch(airingAt * 1000),
    precise: precise,
  );
}
