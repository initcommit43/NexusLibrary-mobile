import 'package:json_annotation/json_annotation.dart';

/// An external service a library can be imported from. Mirrors
/// `dev.nexus.core.domain.Provider`, renamed here only because `Provider` is Riverpod's.
///
/// The app never starts an import — that is deliberately web-only — but it reads this to say
/// where an entry came from.
@JsonEnum(valueField: 'wire')
enum ImportProvider {
  steam('STEAM'),
  anilist('ANILIST'),
  myAnimeList('MAL'),
  simkl('SIMKL'),
  goodreads('GOODREADS'),

  /// Never sent; the wire name exists only so the map is total.
  unknown('UNKNOWN');

  const ImportProvider(this.wire);

  /// The name the API uses, in a path, a query string or a body.
  final String wire;
}
