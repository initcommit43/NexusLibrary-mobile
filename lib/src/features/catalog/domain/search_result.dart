import 'package:json_annotation/json_annotation.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/domain/source.dart';

part 'search_result.g.dart';

/// A hit from a search or a browse shelf. Mirrors `dev.nexus.core.adapter.ItemSearchResult`.
///
/// Nothing here is stored server-side: an item is written to the shared cache when somebody
/// tracks it, not because it turned up in a search.
@JsonSerializable(createToJson: false)
class SearchResult {
  const SearchResult({
    required this.mediaType,
    required this.source,
    required this.externalId,
    required this.title,
    this.coverUrl,
    this.releaseDate,
    this.facets = const <String, dynamic>{},
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) => _$SearchResultFromJson(json);

  @JsonKey(unknownEnumValue: MediaType.unknown)
  final MediaType mediaType;

  @JsonKey(unknownEnumValue: Source.unknown)
  final Source source;

  final String externalId;
  final String title;
  final String? coverUrl;
  final DateTime? releaseDate;

  /// What a ranked row shows beside the title - a score, a format, an episode count. Empty for
  /// a plain search hit; a shelf fills in whatever its source happens to know. Untyped because
  /// only the module's own UI reads it.
  @JsonKey(defaultValue: <String, dynamic>{})
  final Map<String, dynamic> facets;
}
