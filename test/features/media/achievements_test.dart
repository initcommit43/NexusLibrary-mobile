import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/catalog/domain/achievement.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';
import 'package:nexus_library/src/features/media/presentation/widgets/achievements_tab.dart';

import '../catalog/detail_fixtures.dart';

TrackedItem _entry({Map<String, dynamic> progressExtra = const <String, dynamic>{}}) => TrackedItem(
  id: 1,
  mediaType: MediaType.game,
  source: Source.igdb,
  externalId: '1',
  title: 'Elden Ring',
  status: TrackingStatus.inProgress,
  isFavourite: false,
  progressExtra: progressExtra,
);

Achievement _achievement(String id, {bool hidden = false}) => Achievement(
  id: id,
  name: id,
  description: 'Defeated $id',
  icon: 'https://example.com/$id.jpg',
  lockedIcon: 'https://example.com/$id-grey.jpg',
  hidden: hidden,
);

void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    // A phone's width, and room enough that every row is laid out and tappable.
    tester.view.physicalSize = const Size(402, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: NexusTheme.light(),
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
  }

  group('the catalogue', () {
    test('is read off the shared item, where anyone who synced it left it', () {
      final media = reZero(
        extraMetadata: <String, dynamic>{
          'achievements': <dynamic>[
            <String, dynamic>{
              'id': 'GODRICK',
              'name': 'Shardbearer Godrick',
              'description': 'Defeated Shardbearer Godrick',
              'icon': 'https://example.com/a.jpg',
              'lockedIcon': 'https://example.com/a-grey.jpg',
              'hidden': true,
            },
          ],
        },
      );

      final catalogue = achievementCatalogue(media);

      expect(catalogue.single.id, 'GODRICK');
      expect(catalogue.single.name, 'Shardbearer Godrick');
      expect(catalogue.single.hidden, isTrue);
      expect(catalogue.single.lockedIcon, 'https://example.com/a-grey.jpg');
    });

    test('is empty rather than throwing on a shape it does not recognise', () {
      expect(achievementCatalogue(reZero()), isEmpty);
      expect(
        achievementCatalogue(reZero(extraMetadata: <String, dynamic>{'achievements': 'soon'})),
        isEmpty,
      );
      // A row with no id cannot be matched against an unlock, so it is dropped.
      expect(
        achievementCatalogue(
          reZero(
            extraMetadata: <String, dynamic>{
              'achievements': <dynamic>[
                <String, dynamic>{'name': 'Nameless'},
              ],
            },
          ),
        ),
        isEmpty,
      );
    });

    test('falls back to the earned icon where a source ships only one', () {
      const one = Achievement(id: 'A', icon: 'earned.jpg');
      expect(one.iconFor(unlocked: true), 'earned.jpg');
      expect(one.iconFor(unlocked: false), 'earned.jpg');
      expect(_achievement('B').iconFor(unlocked: false), 'https://example.com/B-grey.jpg');
    });
  });

  group('progress', () {
    test('is read off the entry, which is where the unlocks live', () {
      final progress = achievementProgress(
        _entry(
          progressExtra: <String, dynamic>{
            'achievements': <String, dynamic>{
              'unlocked': <dynamic>['A', 'B'],
              'unlockedAt': <String, dynamic>{'A': 1646000000},
              'total': 42,
            },
          },
        ),
      );

      expect(progress?.unlocked, <String>{'A', 'B'});
      expect(progress?.unlockedAt['A'], 1646000000);
      expect(progress?.total, 42);
      expect(progress?.percent, 5);
    });

    test('is nothing at all where the reader does not track the game', () {
      expect(achievementProgress(null), isNull);
      expect(achievementProgress(_entry()), isNull);
    });

    test('counts nought rather than dividing by nought on a game with none', () {
      const progress = AchievementProgress(
        unlocked: <String>{},
        unlockedAt: <String, int>{},
        total: 0,
      );
      expect(progress.percent, 0);
    });
  });

  group('the tab', () {
    final catalogue = <Achievement>[
      for (var i = 0; i < 8; i++) _achievement('A$i'),
      _achievement('SECRET', hidden: true),
    ];

    testWidgets('shows what was earned and holds the rest back', (tester) async {
      await pump(
        tester,
        AchievementsTab(
          catalogue: catalogue,
          progress: const AchievementProgress(
            unlocked: <String>{'A0', 'A1'},
            unlockedAt: <String, int>{},
            total: 9,
          ),
        ),
      );

      expect(find.text('2 of 9'), findsOneWidget);
      expect(find.text('22% complete'), findsOneWidget);
      expect(find.text('A0'), findsOneWidget);
      // Seven locked, and their names are the spoiler.
      expect(find.text('A2'), findsNothing);
      expect(find.text('Show 7 locked'), findsOneWidget);
    });

    testWidgets('withholds a hidden achievement even once the locked ones are shown', (
      tester,
    ) async {
      await pump(
        tester,
        AchievementsTab(
          catalogue: catalogue,
          progress: const AchievementProgress(
            unlocked: <String>{'A0'},
            unlockedAt: <String, int>{},
            total: 9,
          ),
        ),
      );

      await tester.tap(find.text('Show 8 locked'));
      await tester.pumpAndSettle();
      // The hidden one is ninth, so the list has to be opened as well as unlocked.
      await tester.tap(find.text('Show all 9'));
      await tester.pumpAndSettle();

      expect(find.text('Hidden achievement'), findsOneWidget);
      expect(find.text('Defeated SECRET'), findsNothing);
    });

    testWidgets('is a count and an invitation on a game the reader does not track', (
      tester,
    ) async {
      await pump(tester, AchievementsTab(catalogue: catalogue, progress: null));

      expect(find.text('9 achievements'), findsOneWidget);
      expect(find.text('Add this to your list to track them'), findsOneWidget);
      expect(find.text('Show 9 locked'), findsOneWidget);
    });

    testWidgets('opens the long list only when asked', (tester) async {
      await pump(
        tester,
        AchievementsTab(
          catalogue: catalogue,
          progress: AchievementProgress(
            unlocked: <String>{for (final one in catalogue) one.id},
            unlockedAt: const <String, int>{},
            total: 9,
          ),
        ),
      );

      expect(find.text('A0'), findsOneWidget);
      expect(find.text('A7'), findsNothing);
      expect(find.text('Show all 9'), findsOneWidget);

      await tester.tap(find.text('Show all 9'));
      await tester.pumpAndSettle();

      expect(find.text('A7'), findsOneWidget);
      expect(find.text('Show 6'), findsOneWidget);
    });
  });
}
