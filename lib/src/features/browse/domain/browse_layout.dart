import '../../catalog/domain/filter_field.dart';
import '../../catalog/domain/search_result.dart';

/// The shelf whose rows are ranked, and so read down as a list rather than across as covers.
/// Matched by id the way the web matches it: the order is the whole point of that row.
const String rankedShelfId = 'top';

/// How many places the ranked list shows before "See all" takes over, as drawn.
const int rankedPlaces = 5;

/// The controls a browse page draws, laid out in rows.
///
/// Two shapes of row, and the full-width ones lead. A multi-select takes a row to itself,
/// since its chosen values need the width; the single selects pair off two to a row; and an
/// odd select takes a full row rather than sitting half-empty beside nothing.
///
/// Grouping every full-width row above the paired ones is what keeps the page from reading as
/// a broken grid — a lone half-width control between two full-width ones looks like a mistake,
/// and two lone halves in separate rows look like two mistakes.
///
/// The pairing runs across the whole list rather than only between neighbours: a source that
/// declares a select, then a multi, then another select still gets its two selects side by
/// side. The free-text field is not here at all — browse asks it through the pull-down search
/// — and a kind this build does not know is left out.
List<List<FilterField>> filterRows(List<FilterField> fields) {
  final wide = <List<FilterField>>[];
  final selects = <FilterField>[];

  for (final field in fields) {
    switch (field.kind) {
      case FilterKind.multi:
        wide.add(<FilterField>[field]);
      case FilterKind.select:
        selects.add(field);
      case FilterKind.text || FilterKind.unknown:
        break;
    }
  }

  final pairs = <List<FilterField>>[];
  for (var i = 0; i + 1 < selects.length; i += 2) {
    pairs.add(<FilterField>[selects[i], selects[i + 1]]);
  }
  if (selects.length.isOdd) wide.add(<FilterField>[selects.last]);

  return <List<FilterField>>[...wide, ...pairs];
}

/// The field the pull-down search types into, or null where the source offers none.
FilterField? searchFieldOf(List<FilterField> fields) {
  for (final field in fields) {
    if (field.kind == FilterKind.text) return field;
  }
  return null;
}

/// One group of options in a picker sheet, under its heading where it has one.
typedef OptionSection = ({String? heading, List<FilterOption> options});

/// AniList sends genres and tags as one list, telling them apart by a prefix on the value.
const Map<String, String> _sectionHeadings = <String, String>{'genre': 'Genres', 'tag': 'Tags'};

/// A control's options split the way the sheet draws them.
///
/// Only a prefix this build recognises becomes a heading. Anything else stays in one plain
/// group, because a colon in some other source's value is not a promise that it means a kind.
List<OptionSection> optionSections(List<FilterOption> options) {
  final grouped = <String?, List<FilterOption>>{};
  for (final option in options) {
    final colon = option.value.indexOf(':');
    final prefix = colon > 0 ? option.value.substring(0, colon) : null;
    final heading = _sectionHeadings[prefix];
    (grouped[heading] ??= <FilterOption>[]).add(option);
  }
  return <OptionSection>[
    for (final MapEntry(:key, :value) in grouped.entries) (heading: key, options: value),
  ];
}

/// The genres a ranked row shows under its title.
List<String> rankedGenres(SearchResult result) {
  final genres = result.facets['genres'];
  return genres is List ? <String>[for (final genre in genres) '$genre'] : const <String>[];
}

/// The facts a ranked row is ranked by: "91% · TV · 28 episodes · 2023".
///
/// Facets are untyped on purpose, so anything missing or of the wrong shape is left out of
/// the line rather than guessed at.
String rankedFacts(SearchResult result) {
  final facets = result.facets;
  final score = facets['score'];
  final format = facets['format'];
  final episodes = facets['episodes'];
  final chapters = facets['chapters'];

  return <String>[
    if (score is num) '${score.round()}%',
    if (format is String && format.isNotEmpty) format,
    if (episodes is int) '$episodes episodes',
    if (chapters is int) '$chapters chapters',
    if (result.releaseDate != null) '${result.releaseDate!.year}',
  ].join(' · ');
}
