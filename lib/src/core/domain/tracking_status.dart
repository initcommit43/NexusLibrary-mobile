import 'package:json_annotation/json_annotation.dart';

/// Mirrors `dev.nexus.core.domain.TrackingStatus`.
enum TrackingStatus {
  @JsonValue('PLANNING')
  planning,
  @JsonValue('IN_PROGRESS')
  inProgress,
  @JsonValue('COMPLETED')
  completed,
  @JsonValue('PAUSED')
  paused,
  @JsonValue('DROPPED')
  dropped,
  unknown,
}
