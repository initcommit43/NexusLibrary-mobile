import 'package:json_annotation/json_annotation.dart';

import '../../../core/domain/activity_type.dart';
import '../../../core/domain/media_type.dart';
import '../../../core/domain/source.dart';

part 'activity_event.g.dart';

/// One line of the feed. Mirrors `ActivityController.ActivityResponse`.
///
/// Everything naming a title is nullable, and not by accident: an import or a sync happened
/// to a run rather than to a title, so it arrives with no cover, no name and no source. What
/// it touched is in [payload], which every event carries.
@JsonSerializable(createToJson: false)
class ActivityEvent {
  const ActivityEvent({
    required this.id,
    required this.type,
    required this.createdAt,
    this.mediaType,
    this.title,
    this.coverUrl,
    this.source,
    this.externalId,
    this.payload = const <String, dynamic>{},
  });

  factory ActivityEvent.fromJson(Map<String, dynamic> json) => _$ActivityEventFromJson(json);

  /// Prefixed by which half of the feed it came from — this app's, or an import's — which is
  /// why it is a string rather than a row id.
  final String id;

  @JsonKey(unknownEnumValue: ActivityType.unknown)
  final ActivityType type;

  @JsonKey(unknownEnumValue: MediaType.unknown)
  final MediaType? mediaType;

  final String? title;
  final String? coverUrl;

  @JsonKey(unknownEnumValue: Source.unknown)
  final Source? source;

  final String? externalId;

  @JsonKey(defaultValue: <String, dynamic>{})
  final Map<String, dynamic> payload;

  final DateTime createdAt;

  /// Whether this row can lead anywhere. A run has no title page to open.
  bool get hasTitle => source != null && externalId != null;
}
