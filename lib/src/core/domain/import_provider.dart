import 'package:json_annotation/json_annotation.dart';

/// An external service a library can be imported from. Mirrors
/// `dev.nexus.core.domain.Provider`, renamed here only because `Provider` is Riverpod's.
///
/// The app never starts an import — that is deliberately web-only — but it reads this to say
/// where an entry came from.
enum ImportProvider {
  @JsonValue('STEAM')
  steam,
  @JsonValue('ANILIST')
  anilist,
  @JsonValue('MAL')
  myAnimeList,
  @JsonValue('SIMKL')
  simkl,
  @JsonValue('GOODREADS')
  goodreads,
  unknown,
}
