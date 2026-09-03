import 'package:json_annotation/json_annotation.dart';

/// Mirrors `dev.nexus.core.domain.MediaType`.
///
/// [unknown] has no counterpart on the server. It exists because an installed build cannot be
/// corrected when the server learns a new kind: v1 promises only that nothing is renamed or
/// removed, so a value this app has never heard of has to be survivable rather than fatal.
enum MediaType {
  @JsonValue('GAME')
  game,
  @JsonValue('MOVIE')
  movie,
  @JsonValue('SHOW')
  show,
  @JsonValue('ANIME')
  anime,
  @JsonValue('MANGA')
  manga,
  @JsonValue('BOOK')
  book,
  unknown,
}
