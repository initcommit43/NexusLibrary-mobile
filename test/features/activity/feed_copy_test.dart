import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/activity_type.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/notification_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/features/activity/domain/activity_event.dart';
import 'package:nexus_library/src/features/activity/domain/feed_copy.dart';
import 'package:nexus_library/src/features/notifications/domain/notification_item.dart';

NotificationItem _notification({
  required NotificationType type,
  Map<String, dynamic> payload = const <String, dynamic>{},
}) => NotificationItem(
  id: 1,
  type: type,
  mediaType: MediaType.anime,
  title: 'Frieren',
  source: Source.anilist,
  externalId: '1',
  isRead: false,
  createdAt: DateTime.utc(2026, 9, 5),
  payload: payload,
);

ActivityEvent _event({
  required ActivityType type,
  MediaType? mediaType = MediaType.anime,
  Map<String, dynamic> payload = const <String, dynamic>{},
  DateTime? at,
}) => ActivityEvent(
  id: 'own:1',
  type: type,
  mediaType: mediaType,
  title: 'Frieren',
  createdAt: at ?? DateTime.utc(2026, 9, 5, 20, 14),
  payload: payload,
);

void main() {
  group('notificationMessage', () {
    test('names the episode the payload carries', () {
      expect(
        notificationMessage(_notification(
          type: NotificationType.episodeAired,
          payload: <String, dynamic>{'episode': 12},
        )),
        'Episode 12 aired',
      );
    });

    test('still says something where the payload has no number', () {
      expect(
        notificationMessage(_notification(type: NotificationType.episodeAired)),
        'A new episode aired',
      );
    });

    test('covers the other kind the sweep writes', () {
      expect(
        notificationMessage(_notification(type: NotificationType.titleAdded)),
        'New season added',
      );
    });
  });

  group('runTitle', () {
    test('names the provider an import ran against', () {
      expect(
        runTitle(_event(
          type: ActivityType.imported,
          payload: <String, dynamic>{'provider': 'AniList'},
        )),
        'Imported from AniList',
      );
    });

    test('words a later run differently', () {
      expect(
        runTitle(_event(
          type: ActivityType.synced,
          payload: <String, dynamic>{'provider': 'Steam'},
        )),
        'Steam sync',
      );
    });

    test('falls back where the payload names nobody', () {
      expect(runTitle(_event(type: ActivityType.imported)), 'Imported from a provider');
    });
  });

  group('describeActivity', () {
    test('counts what a run brought in and moved on', () {
      expect(
        describeActivity(_event(
          type: ActivityType.imported,
          payload: <String, dynamic>{'added': 318, 'advanced': 12},
        )),
        '318 titles in, 12 titles on',
      );
    });

    test('drops the half of a run that did nothing, and keeps the singular', () {
      expect(
        describeActivity(_event(
          type: ActivityType.imported,
          payload: <String, dynamic>{'added': 1, 'advanced': 0},
        )),
        '1 title in',
      );
    });

    test('names a status in the words of its medium', () {
      expect(
        describeActivity(_event(
          type: ActivityType.statusChange,
          payload: <String, dynamic>{'from': 'PLANNING', 'to': 'IN_PROGRESS'},
        )),
        'Plan to watch → Watching',
      );
      expect(
        describeActivity(_event(
          type: ActivityType.statusChange,
          mediaType: MediaType.manga,
          payload: <String, dynamic>{'from': 'PLANNING', 'to': 'IN_PROGRESS'},
        )),
        'Plan to read → Reading',
      );
    });

    test('says a status reached from nothing as something the reader did', () {
      String reached(String to, {MediaType mediaType = MediaType.anime}) =>
          describeActivity(_event(
            type: ActivityType.statusChange,
            mediaType: mediaType,
            payload: <String, dynamic>{'to': to},
          ));

      expect(reached('COMPLETED'), 'Completed');
      expect(reached('IN_PROGRESS'), 'Started watching');
      expect(reached('IN_PROGRESS', mediaType: MediaType.game), 'Started playing');
      expect(reached('PLANNING'), 'Planned to watch');
      expect(reached('PLANNING', mediaType: MediaType.manga), 'Planned to read');
      expect(reached('PAUSED'), 'Put on hold');
      expect(reached('DROPPED'), 'Dropped');
    });

    test('says where something landed when it was only just added', () {
      expect(
        describeActivity(_event(
          type: ActivityType.added,
          payload: <String, dynamic>{'status': 'PLANNING'},
        )),
        'Added to Plan to watch',
      );
      expect(describeActivity(_event(type: ActivityType.added)), 'Added to your library');
    });

    test('shows a rating on the scale the input uses', () {
      expect(
        describeActivity(_event(type: ActivityType.rated, payload: <String, dynamic>{'to': 90})),
        'Rated 9.0',
      );
    });

    test('reads progress as a move, and playtime as hours', () {
      expect(
        describeActivity(_event(
          type: ActivityType.progress,
          payload: <String, dynamic>{'from': 10, 'to': 11},
        )),
        'Progress 10 → 11',
      );
      expect(
        describeActivity(_event(
          type: ActivityType.progress,
          mediaType: MediaType.game,
          payload: <String, dynamic>{'to': 5400, 'unit': 'MINUTES'},
        )),
        'Played 90.0 hours',
      );
    });

    test('repeats what a provider said rather than translating it', () {
      expect(
        describeActivity(_event(
          type: ActivityType.external,
          payload: <String, dynamic>{'status': 'watched', 'progress': 'episode 5'},
        )),
        'Watched episode 5',
      );
    });

    test('does not throw on a payload it does not recognise', () {
      expect(
        describeActivity(_event(
          type: ActivityType.statusChange,
          payload: <String, dynamic>{'to': 'SOMETHING_NEW'},
        )),
        'Moved to SOMETHING_NEW',
      );
    });
  });

  group('times', () {
    final now = DateTime.utc(2026, 9, 5, 12);

    test('shortens how long ago something was', () {
      expect(relativeAge(now.subtract(const Duration(seconds: 20)), now: now), 'now');
      expect(relativeAge(now.subtract(const Duration(minutes: 17)), now: now), '17m');
      expect(relativeAge(now.subtract(const Duration(hours: 5)), now: now), '5h');
      expect(relativeAge(now.subtract(const Duration(days: 3)), now: now), '3d');
    });

    test('pads a clock time to four digits', () {
      expect(clockTime(DateTime.utc(2026, 9, 5, 9, 5)), '09:05');
      expect(clockTime(DateTime.utc(2026, 9, 5, 20, 14)), '20:14');
    });

    test('heads the recent days by name and the rest by date', () {
      expect(dayLabel(DateTime.utc(2026, 9, 5, 3), now: now), 'Today');
      expect(dayLabel(DateTime.utc(2026, 9, 4, 23), now: now), 'Yesterday');
      expect(dayLabel(DateTime.utc(2026, 9, 2), now: now), '2 September');
    });
  });

  group('groupByDay', () {
    test('splits the feed into days, keeping the order it arrived in', () {
      final groups = groupByDay(<ActivityEvent>[
        _event(type: ActivityType.progress, at: DateTime.utc(2026, 9, 5, 20)),
        _event(type: ActivityType.progress, at: DateTime.utc(2026, 9, 5, 8)),
        _event(type: ActivityType.progress, at: DateTime.utc(2026, 9, 4, 23)),
      ]);

      expect(groups, hasLength(2));
      expect(groups.first.events, hasLength(2));
      expect(groups.last.events, hasLength(1));
      expect(groups.first.day, DateTime(2026, 9, 5));
    });

    test('is empty for an empty feed', () {
      expect(groupByDay(const <ActivityEvent>[]), isEmpty);
    });
  });
}
