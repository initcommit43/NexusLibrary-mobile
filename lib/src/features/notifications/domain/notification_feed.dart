import 'package:json_annotation/json_annotation.dart';

import 'notification_item.dart';

part 'notification_feed.g.dart';

/// What is waiting, and how much of it is new. Mirrors `NotificationController.Waiting`.
///
/// The count travels with the rows rather than being counted from them: it is the count of
/// everything unread, not of what fitted in this page.
@JsonSerializable(createToJson: false)
class NotificationFeed {
  const NotificationFeed({this.items = const <NotificationItem>[], this.unread = 0});

  factory NotificationFeed.fromJson(Map<String, dynamic> json) =>
      _$NotificationFeedFromJson(json);

  final List<NotificationItem> items;
  final int unread;
}
