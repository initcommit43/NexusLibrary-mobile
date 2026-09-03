import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/json_endpoints.dart';
import '../domain/activity_day.dart';
import '../domain/activity_event.dart';

part 'activity_api.g.dart';

/// The `/activity` endpoints: what the reader has done, and when.
class ActivityApi {
  ActivityApi(this._dio);

  /// The server's own default. Named here so a caller that wants the default does not have to
  /// know it, and so asking for more is a deliberate act.
  static const int defaultLimit = 50;

  final Dio _dio;

  Future<List<ActivityEvent>> feed({int limit = defaultLimit}) => sendJson(
    () => _dio.get<dynamic>('/activity', queryParameters: <String, dynamic>{'limit': limit}),
    (body) => manyJson(body, ActivityEvent.fromJson),
  );

  /// Forgets one event of the reader's own. The entry it was about is untouched.
  Future<void> forget(String activityId) => sendJson(
    () => _dio.delete<void>('/activity/${Uri.encodeComponent(activityId)}'),
    (_) {},
  );

  /// The days behind today that saw anything. Empty days are absent rather than zero.
  Future<List<ActivityDay>> history({int weeks = 30, List<MediaType> mediaTypes = const []}) =>
      sendJson(
        () => _dio.get<dynamic>(
          '/activity/history',
          queryParameters: <String, dynamic>{
            'weeks': weeks,
            if (mediaTypes.isNotEmpty)
              'mediaTypes': <String>[for (final type in mediaTypes) type.wire],
          },
        ),
        (body) => manyJson(body, ActivityDay.fromJson),
      );
}

@Riverpod(keepAlive: true)
ActivityApi activityApi(Ref ref) => ActivityApi(ref.watch(apiClientProvider));
