import 'package:json_annotation/json_annotation.dart';

/// Mirrors `dev.nexus.core.domain.TrackingStatus`.
@JsonEnum(valueField: 'wire')
enum TrackingStatus {
  planning('PLANNING'),
  inProgress('IN_PROGRESS'),
  completed('COMPLETED'),
  paused('PAUSED'),
  dropped('DROPPED'),

  /// Never sent; the wire name exists only so the map is total.
  unknown('UNKNOWN');

  const TrackingStatus(this.wire);

  /// The name the API uses, in a path, a query string or a body.
  final String wire;
}
