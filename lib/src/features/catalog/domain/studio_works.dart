import 'package:json_annotation/json_annotation.dart';

import 'detail_json.dart';
import 'search_result.dart';

part 'studio_works.g.dart';

/// A studio, and one page of what it made. Mirrors `dev.nexus.core.adapter.StudioBrowse.Works`.
@JsonSerializable(createToJson: false)
class StudioWorks {
  const StudioWorks({this.name, this.items = const <SearchResult>[], this.hasMore = false});

  factory StudioWorks.fromJson(Map<String, dynamic> json) => _$StudioWorksFromJson(json);

  /// Null until the source says what it is called. The same page holds producers, so calling
  /// it a studio in the meantime would be a guess that is wrong half the time.
  final String? name;

  /// Newest first, as the source lists them.
  @JsonKey(defaultValue: <SearchResult>[])
  final List<SearchResult> items;

  final bool hasMore;
}

/// What a work with no date yet is filed under, as the source itself files it.
const String undatedYear = 'TBA';

/// A studio's work grouped by the year it came out. A port of the web's `byYear`.
///
/// Undated work leads whichever way the years run: what a studio has coming is what anyone
/// following them is looking for, and a release with no date is a release announced.
List<({String year, List<SearchResult> works})> worksByYear(
  List<SearchResult> works, {
  required bool newestFirst,
}) {
  final years = <String, List<SearchResult>>{};
  for (final work in works) {
    final year = work.releaseDate == null ? undatedYear : '${work.releaseDate!.year}';
    years.putIfAbsent(year, () => <SearchResult>[]).add(work);
  }

  final order = years.keys.toList()
    ..sort((one, other) {
      if (one == undatedYear) return -1;
      if (other == undatedYear) return 1;
      return newestFirst ? other.compareTo(one) : one.compareTo(other);
    });
  return <({String year, List<SearchResult> works})>[
    for (final year in order) (year: year, works: years[year]!),
  ];
}

/// "TV · 12 eps", "Movie": the format, and however much of a length the source knew.
String studioWorkCaption(SearchResult work) {
  final episodes = work.facets['episodes'];
  final chapters = work.facets['chapters'];
  return <String>[
    ?formatLabel(work.facets['format']),
    if (episodes is int) '$episodes eps' else if (chapters is int) '$chapters ch',
  ].join(' · ');
}
