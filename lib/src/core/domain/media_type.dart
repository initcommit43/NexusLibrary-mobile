import 'package:json_annotation/json_annotation.dart';

/// Mirrors `dev.nexus.core.domain.MediaType`.
///
/// [unknown] has no counterpart on the server. It exists because an installed build cannot be
/// corrected when the server learns a new kind: v1 promises only that nothing is renamed or
/// removed, so a value this app has never heard of has to be survivable rather than fatal.
@JsonEnum(valueField: 'wire')
enum MediaType {
  game('GAME'),
  movie('MOVIE'),
  show('SHOW'),
  anime('ANIME'),
  manga('MANGA'),
  book('BOOK'),

  /// Never sent; the wire name exists only so the map is total.
  unknown('UNKNOWN');

  const MediaType(this.wire);

  /// The name the API uses, in a path, a query string or a body.
  final String wire;
}
