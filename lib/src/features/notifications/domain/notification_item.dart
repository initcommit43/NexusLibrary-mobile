import 'package:json_annotation/json_annotation.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/domain/notification_type.dart';
import '../../../core/domain/source.dart';

part 'notification_item.g.dart';

/// One line of what was waiting. Mirrors `NotificationController.NotificationResponse`.
///
/// Always about a title, unlike an activity row: the sweep that writes these reads shelves.
@JsonSerializable(createToJson: false)
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.type,
    required this.mediaType,
    required this.title,
    required this.source,
    required this.externalId,
    required this.isRead,
    required this.createdAt,
    this.coverUrl,
    this.payload = const <String, dynamic>{},
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) =>
      _$NotificationItemFromJson(json);

  final int id;

  @JsonKey(unknownEnumValue: NotificationType.unknown)
  final NotificationType type;

  @JsonKey(unknownEnumValue: MediaType.unknown)
  final MediaType mediaType;

  final String title;
  final String? coverUrl;

  @JsonKey(unknownEnumValue: Source.unknown)
  final Source source;

  final String externalId;

  /// The one thing that makes a row look new.
  @JsonKey(name: 'read')
  final bool isRead;

  @JsonKey(defaultValue: <String, dynamic>{})
  final Map<String, dynamic> payload;

  final DateTime createdAt;
}
