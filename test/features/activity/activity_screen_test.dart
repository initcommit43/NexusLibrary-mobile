import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/activity_type.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/notification_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/activity/data/activity_api.dart';
import 'package:nexus_library/src/features/activity/domain/activity_day.dart';
import 'package:nexus_library/src/features/activity/domain/activity_event.dart';
import 'package:nexus_library/src/features/activity/presentation/activity_screen.dart';
import 'package:nexus_library/src/features/notifications/data/notifications_api.dart';
import 'package:nexus_library/src/features/notifications/domain/notification_feed.dart';
import 'package:nexus_library/src/features/notifications/domain/notification_item.dart';

NotificationItem _item(int id, {required bool read, String title = 'Frieren'}) =>
    NotificationItem(
      id: id,
      type: NotificationType.episodeAired,
      mediaType: MediaType.anime,
      title: title,
      source: Source.anilist,
      externalId: '$id',
      isRead: read,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      payload: const <String, dynamic>{'episode': 12},
    );

class _FakeNotificationsApi implements NotificationsApi {
  _FakeNotificationsApi(this.items);

  List<NotificationItem> items;
  final List<int> marked = <int>[];
  int markAllCalls = 0;

  NotificationFeed get _feed => NotificationFeed(
    items: items,
    unread: items.where((item) => !item.isRead).length,
  );

  @override
  Future<NotificationFeed> waiting({
    int limit = 30,
    List<MediaType> mediaTypes = const <MediaType>[],
  }) async => _feed;

  @override
  Future<NotificationFeed> markRead(
    int notificationId, {
    int limit = 30,
    List<MediaType> mediaTypes = const <MediaType>[],
  }) async {
    marked.add(notificationId);
    items = <NotificationItem>[
      for (final item in items)
        if (item.id == notificationId)
          _item(item.id, read: true, title: item.title)
        else
          item,
    ];
    return _feed;
  }

  @override
  Future<NotificationFeed> markAllRead({
    int limit = 30,
    List<MediaType> mediaTypes = const <MediaType>[],
  }) async {
    markAllCalls++;
    items = <NotificationItem>[
      for (final item in items) _item(item.id, read: true, title: item.title),
    ];
    return _feed;
  }
}

class _FakeActivityApi implements ActivityApi {
  _FakeActivityApi(this.events);

  final List<ActivityEvent> events;

  @override
  Future<List<ActivityEvent>> feed({int limit = 30}) async => events;

  @override
  Future<void> forget(String activityId) => throw UnimplementedError();

  @override
  Future<List<ActivityDay>> history({
    int weeks = 30,
    List<MediaType> mediaTypes = const <MediaType>[],
  }) => throw UnimplementedError();
}

void main() {
  late _FakeNotificationsApi notifications;

  Future<void> pump(
    WidgetTester tester, {
    List<NotificationItem> waiting = const <NotificationItem>[],
    List<ActivityEvent> events = const <ActivityEvent>[],
  }) async {
    notifications = _FakeNotificationsApi(<NotificationItem>[...waiting]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationsApiProvider.overrideWithValue(notifications),
          activityApiProvider.overrideWithValue(_FakeActivityApi(events)),
        ],
        child: MaterialApp(theme: NexusTheme.light(), home: const ActivityScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('opens on what was waiting', (tester) async {
    await pump(tester, waiting: <NotificationItem>[_item(1, read: false)]);

    expect(find.text('Frieren'), findsOneWidget);
    expect(find.text('Episode 12 aired'), findsOneWidget);
  });

  testWidgets('says so when nothing is waiting', (tester) async {
    await pump(tester);

    expect(find.textContaining('Nothing waiting'), findsOneWidget);
  });

  testWidgets('marks a notification read when it is dragged aside', (tester) async {
    await pump(tester, waiting: <NotificationItem>[_item(1, read: false)]);

    await tester.drag(find.text('Frieren'), const Offset(-400, 0));
    await tester.pumpAndSettle();

    expect(notifications.marked, <int>[1]);
    // The row stays: marking something read changes how it looks, not whether it happened.
    expect(find.text('Frieren'), findsOneWidget);
  });

  testWidgets('a row already read does not move', (tester) async {
    await pump(tester, waiting: <NotificationItem>[_item(1, read: true)]);

    await tester.drag(find.text('Frieren'), const Offset(-400, 0));
    await tester.pumpAndSettle();

    expect(notifications.marked, isEmpty);
  });

  testWidgets('titles itself after the tab in view', (tester) async {
    await pump(tester, waiting: <NotificationItem>[_item(1, read: false)]);

    // The tab label and the title read the same word, so both are present twice.
    expect(find.text('Notifications'), findsNWidgets(2));

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();

    expect(find.text('Activity'), findsNWidgets(2));
    expect(find.text('Notifications'), findsOneWidget);
  });

  testWidgets('clears every unread mark at once', (tester) async {
    await pump(tester, waiting: <NotificationItem>[
      _item(1, read: false),
      _item(2, read: false, title: 'Vinland Saga'),
    ]);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(notifications.markAllCalls, 1);
  });

  testWidgets('the control stays put on the activity tab rather than vanishing', (tester) async {
    await pump(tester, waiting: <NotificationItem>[_item(1, read: false)]);

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();

    // Still there, but it has nothing to do on this half.
    expect(find.text('Mark all read'), findsOneWidget);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(notifications.markAllCalls, 0);
  });

  testWidgets('does nothing when there is nothing unread', (tester) async {
    await pump(tester, waiting: <NotificationItem>[_item(1, read: true)]);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(notifications.markAllCalls, 0);
  });

  testWidgets('switches to the activity half, grouped by day', (tester) async {
    await pump(
      tester,
      events: <ActivityEvent>[
        ActivityEvent(
          id: 'own:1',
          type: ActivityType.progress,
          mediaType: MediaType.anime,
          title: 'Vinland Saga',
          createdAt: DateTime.now(),
          payload: const <String, dynamic>{'from': 10, 'to': 11},
        ),
      ],
    );

    await tester.tap(find.text('Activity').last);
    await tester.pumpAndSettle();

    expect(find.text('Vinland Saga'), findsOneWidget);
    expect(find.text('Progress 10 → 11'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
  });
}
