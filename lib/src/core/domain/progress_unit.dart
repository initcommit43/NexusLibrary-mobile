import 'package:json_annotation/json_annotation.dart';

/// What a progress number counts. Mirrors `dev.nexus.core.domain.ProgressUnit`.
enum ProgressUnit {
  @JsonValue('EPISODES')
  episodes,
  @JsonValue('CHAPTERS')
  chapters,
  @JsonValue('PAGES')
  pages,
  @JsonValue('MINUTES')
  minutes,
  unknown,
}
