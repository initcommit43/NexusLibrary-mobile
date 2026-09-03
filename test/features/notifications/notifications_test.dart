import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/notification_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/features/notifications/application/notifications_controller.dart';
import 'package:nexus_library/src/features/notifications/data/notifications_api.dart';
import 'package:nexus_library/src/features/notifications/domain/notification_feed.dart';
import 'package:nexus_library/src/features/notifications/domain/notification_item.dart';

Map<String, dynamic> _row({int id = 3, bool read = false}) => <String, dynamic>{
  'id': id,
  'type': 'EPISODE_AIRED',
  'mediaType': 'ANIME',
  'title': 'Frieren',
  'coverUrl': 'https://example.test/cover.jpg',
  'source': 'ANILIST',
  'externalId': '52991',
  'payload': <String, dynamic>{'episode': 13},
  'read': read,
  'createdAt': '2026-09-02T19:04:11Z',
};

class _Server implements HttpClientAdapter {
  _Server(this._respond);

  final ResponseBody Function(RequestOptions options) _respond;

  final List<RequestOptions> seen = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(options);
    return _respond(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(dynamic body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: <String, List<String>>{
    Headers.contentTypeHeader: <String>[Headers.jsonContentType],
  },
);

({NotificationsApi api, _Server server}) _build(
  ResponseBody Function(RequestOptions options) respond,
) {
  final server = _Server(respond);
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
    ..httpClientAdapter = server;
  return (api: NotificationsApi(dio), server: server);
}

/// Answers with a panel whose unread count is the server's to decide, so a test can prove the
/// client takes it rather than counting the rows itself.
class _FakeNotificationsApi implements NotificationsApi {
  NotificationFeed feed = NotificationFeed(
    items: <NotificationItem>[_item(1), _item(2)],
    unread: 2,
  );

  int markedRead = 0;
  int markedAllRead = 0;

  static NotificationItem _item(int id, {bool read = false}) => NotificationItem(
    id: id,
    type: NotificationType.episodeAired,
    mediaType: MediaType.anime,
    title: 'Frieren',
    source: Source.anilist,
    externalId: '52991',
    isRead: read,
    createdAt: DateTime.utc(2026, 9, 2),
  );

  @override
  Future<NotificationFeed> waiting({
    int limit = NotificationsApi.defaultLimit,
    List<MediaType> mediaTypes = const <MediaType>[],
  }) async => feed;

  @override
  Future<NotificationFeed> markRead(
    int notificationId, {
    int limit = NotificationsApi.defaultLimit,
    List<MediaType> mediaTypes = const <MediaType>[],
  }) async {
    markedRead++;
    feed = NotificationFeed(
      items: <NotificationItem>[
        for (final item in feed.items)
          item.id == notificationId ? _item(item.id, read: true) : item,
      ],
      unread: 1,
    );
    return feed;
  }

  @override
  Future<NotificationFeed> markAllRead({
    int limit = NotificationsApi.defaultLimit,
    List<MediaType> mediaTypes = const <MediaType>[],
  }) async {
    markedAllRead++;
    feed = NotificationFeed(
      items: <NotificationItem>[for (final item in feed.items) _item(item.id, read: true)],
      unread: 0,
    );
    return feed;
  }
}

void main() {
  group('the endpoints', () {
    test('reads what is waiting and how much of it is new', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'items': <dynamic>[_row(), _row(id: 4, read: true)],
          'unread': 1,
        }),
      );

      final feed = await built.api.waiting();

      expect(built.server.seen.single.queryParameters, <String, dynamic>{'limit': 50});
      expect(feed.unread, 1);
      expect(feed.items.first.isRead, isFalse);
      expect(feed.items.last.isRead, isTrue);
      expect(feed.items.first.type, NotificationType.episodeAired);
      expect(feed.items.first.payload['episode'], 13);
    });

    test('marks one read and takes the whole panel back', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'items': <dynamic>[_row(read: true)],
          'unread': 0,
        }),
      );

      final feed = await built.api.markRead(3);

      final sent = built.server.seen.single;
      expect(sent.method, 'POST');
      expect(sent.path, '/notifications/3/read');
      expect(feed.unread, 0);
    });

    test('marks the lot read, scoped to the media types given', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{'items': <dynamic>[], 'unread': 0}),
      );

      await built.api.markAllRead(mediaTypes: <MediaType>[MediaType.anime]);

      final sent = built.server.seen.single;
      expect(sent.path, '/notifications/read');
      expect(sent.queryParameters, <String, dynamic>{
        'limit': 50,
        'mediaTypes': <String>['ANIME'],
      });
    });

    test('reads an empty panel without inventing one', () async {
      final built = _build((_) => _json(<String, dynamic>{}));

      final feed = await built.api.waiting();

      expect(feed.items, isEmpty);
      expect(feed.unread, 0);
    });
  });

  group('the controller', () {
    late _FakeNotificationsApi api;
    late ProviderContainer container;

    setUp(() {
      api = _FakeNotificationsApi();
      container = ProviderContainer(
        overrides: [notificationsApiProvider.overrideWithValue(api)],
      );
      addTearDown(container.dispose);
    });

    test('takes the count from the server rather than counting rows', () async {
      await container.read(notificationsProvider.future);

      await container.read(notificationsProvider.notifier).markRead(1);

      expect(api.markedRead, 1);
      expect(container.read(notificationsProvider).value!.unread, 1);
      expect(container.read(unreadNotificationsProvider), 1);
    });

    test('marking the lot read empties the badge', () async {
      await container.read(notificationsProvider.future);

      await container.read(notificationsProvider.notifier).markAllRead();

      expect(api.markedAllRead, 1);
      expect(container.read(unreadNotificationsProvider), 0);
    });

    test('reports nothing new while the panel has not loaded', () {
      expect(container.read(unreadNotificationsProvider), 0);
    });
  });
}
