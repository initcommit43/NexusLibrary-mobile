// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_feed.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationFeed _$NotificationFeedFromJson(Map<String, dynamic> json) =>
    NotificationFeed(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => NotificationItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <NotificationItem>[],
      unread: (json['unread'] as num?)?.toInt() ?? 0,
    );
