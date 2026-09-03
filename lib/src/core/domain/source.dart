import 'package:json_annotation/json_annotation.dart';

/// The external catalogue an item's canonical record comes from. Mirrors
/// `dev.nexus.core.domain.Source`; see MediaType for why an `unknown` value is carried here.
enum Source {
  @JsonValue('IGDB')
  igdb,
  @JsonValue('TMDB')
  tmdb,
  @JsonValue('ANILIST')
  anilist,
  @JsonValue('OPEN_LIBRARY')
  openLibrary,
  unknown,
}
