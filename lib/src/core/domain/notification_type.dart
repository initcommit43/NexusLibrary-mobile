import 'package:json_annotation/json_annotation.dart';

/// Why a notification exists. Mirrors `dev.nexus.core.notifications.NotificationType`.
@JsonEnum(valueField: 'wire')
enum NotificationType {
  /// An episode of something on the reader's shelf aired.
  episodeAired('EPISODE_AIRED'),

  /// Something related to what they watched appeared on the source — a season, a sequel.
  titleAdded('TITLE_ADDED'),

  /// Never sent; the wire name exists only so the map is total.
  unknown('UNKNOWN');

  const NotificationType(this.wire);

  final String wire;
}
