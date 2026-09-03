import 'package:json_annotation/json_annotation.dart';

/// What a progress number counts. Mirrors `dev.nexus.core.domain.ProgressUnit`.
@JsonEnum(valueField: 'wire')
enum ProgressUnit {
  episodes('EPISODES'),
  chapters('CHAPTERS'),
  pages('PAGES'),
  minutes('MINUTES'),

  /// Never sent; the wire name exists only so the map is total.
  unknown('UNKNOWN');

  const ProgressUnit(this.wire);

  /// The name the API uses, in a path, a query string or a body.
  final String wire;
}
