import 'package:json_annotation/json_annotation.dart';

import 'search_result.dart';

part 'browse_page.g.dart';

/// One page of a browse shelf. Mirrors `dev.nexus.core.adapter.BrowseResults`.
@JsonSerializable(createToJson: false)
class BrowsePage {
  const BrowsePage({this.items = const <SearchResult>[], this.hasMore = false});

  factory BrowsePage.fromJson(Map<String, dynamic> json) => _$BrowsePageFromJson(json);

  final List<SearchResult> items;

  /// Whether there is a next page, rather than a total: AniList will report a count and IGDB
  /// will not, and asking every source for a number half of them guess at buys nothing.
  final bool hasMore;
}
