import 'package:json_annotation/json_annotation.dart';

/// The external catalogue an item's canonical record comes from. Mirrors
/// `dev.nexus.core.domain.Source`; see MediaType for why an `unknown` value is carried here.
@JsonEnum(valueField: 'wire')
enum Source {
  igdb('IGDB'),
  tmdb('TMDB'),
  anilist('ANILIST'),
  openLibrary('OPEN_LIBRARY'),

  /// Never sent; the wire name exists only so the map is total.
  unknown('UNKNOWN');

  const Source(this.wire);

  /// The name the API uses, in a path, a query string or a body.
  final String wire;
}
