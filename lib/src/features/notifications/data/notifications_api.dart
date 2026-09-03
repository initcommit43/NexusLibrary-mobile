import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/json_endpoints.dart';
import '../domain/notification_feed.dart';

part 'notifications_api.g.dart';

/// The `/notifications` endpoints.
///
/// Every write answers with the whole panel rather than the row it changed: the unread count
/// moves with it, and a caller that works the new count out from the old is a caller that can
/// be wrong about it.
class NotificationsApi {
  NotificationsApi(this._dio);

  static const int defaultLimit = 50;

  final Dio _dio;

  Future<NotificationFeed> waiting({
    int limit = defaultLimit,
    List<MediaType> mediaTypes = const [],
  }) => sendJson(
    () => _dio.get<dynamic>('/notifications', queryParameters: _scope(limit, mediaTypes)),
    (body) => oneJson(body, NotificationFeed.fromJson),
  );

  Future<NotificationFeed> markRead(
    int notificationId, {
    int limit = defaultLimit,
    List<MediaType> mediaTypes = const [],
  }) => sendJson(
    () => _dio.post<dynamic>(
      '/notifications/$notificationId/read',
      queryParameters: _scope(limit, mediaTypes),
    ),
    (body) => oneJson(body, NotificationFeed.fromJson),
  );

  Future<NotificationFeed> markAllRead({
    int limit = defaultLimit,
    List<MediaType> mediaTypes = const [],
  }) => sendJson(
    () => _dio.post<dynamic>(
      '/notifications/read',
      queryParameters: _scope(limit, mediaTypes),
    ),
    (body) => oneJson(body, NotificationFeed.fromJson),
  );

  Map<String, dynamic> _scope(int limit, List<MediaType> mediaTypes) => <String, dynamic>{
    'limit': limit,
    if (mediaTypes.isNotEmpty)
      'mediaTypes': <String>[for (final type in mediaTypes) type.wire],
  };
}

@Riverpod(keepAlive: true)
NotificationsApi notificationsApi(Ref ref) => NotificationsApi(ref.watch(apiClientProvider));
