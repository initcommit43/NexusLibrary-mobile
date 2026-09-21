import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/poster_card.dart';
import 'package:nexus_library/src/core/ui/rating_tag.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: NexusTheme.light(),
      home: Scaffold(body: Center(child: child)),
    ),
  );

  group('the status badge', () {
    testWidgets('draws one glyph per status the reader can hold', (tester) async {
      const expected = <TrackingStatus, IconData>{
        TrackingStatus.inProgress: CupertinoIcons.play_fill,
        TrackingStatus.planning: CupertinoIcons.clock,
        TrackingStatus.completed: CupertinoIcons.checkmark,
        TrackingStatus.paused: CupertinoIcons.pause_fill,
        TrackingStatus.dropped: CupertinoIcons.xmark,
      };

      for (final MapEntry(key: status, value: icon) in expected.entries) {
        await pump(tester, StatusBadge(status: status));
        expect(find.byIcon(icon), findsOneWidget, reason: '$status');
      }
    });

    testWidgets('draws nothing for a status this build does not know', (tester) async {
      await pump(tester, const StatusBadge(status: TrackingStatus.unknown));

      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('sits at the foot of the cover, under the status menu', (tester) async {
      await pump(
        tester,
        const PosterCard(title: 'Frieren', caption: 'Ep 12 of 28', status: TrackingStatus.completed),
      );

      final cover = tester.getRect(find.byType(PosterCover));
      final badge = tester.getRect(find.byType(StatusBadge));
      final menu = tester.getRect(find.byIcon(CupertinoIcons.ellipsis));

      expect(badge.right, cover.right - 6);
      expect(badge.bottom, cover.bottom - 6);
      expect(badge.top, greaterThan(menu.bottom));
    });

    testWidgets('is left off a title the reader does not track', (tester) async {
      await pump(tester, const PosterCard(title: 'Frieren', caption: '2023'));

      expect(find.byType(StatusBadge), findsNothing);
    });
  });

  group('the rating', () {
    test('reads out of ten with one decimal', () {
      expect(RatingTag.outOfTen(91), '9.1');
      expect(RatingTag.outOfTen(90), '9.0');
      expect(RatingTag.outOfTen(100), '10.0');
      expect(RatingTag.outOfTen(5), '0.5');
    });

    testWidgets('closes the caption line of a card', (tester) async {
      await pump(tester, const PosterCard(title: 'Frieren', caption: 'Ep 12 of 28', rating: 91));

      expect(find.text('9.1'), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.star_fill), findsOneWidget);
      expect(
        tester.getTopRight(find.byType(RatingTag)).dx,
        tester.getTopRight(find.byType(PosterCard)).dx,
      );
    });

    testWidgets('leaves the line alone when there is none', (tester) async {
      await pump(tester, const PosterCard(title: 'Frieren', caption: 'Ep 12 of 28'));

      expect(find.byType(RatingTag), findsNothing);
    });
  });

  group('the caption line', () {
    testWidgets('is not reserved where the medium has nothing to count', (tester) async {
      // A film has no progress unit, so it has no figure and no countdown to print.
      await pump(tester, const PosterCard(title: 'Dune: Part Two', caption: ''));

      expect(
        tester.getSize(find.byType(PosterCard)).height,
        lessThan(PosterCard.heightFor(PosterCard.defaultWidth)),
      );
    });

    testWidgets('is kept for a rating with nothing beside it', (tester) async {
      await pump(tester, const PosterCard(title: 'Dune: Part Two', caption: '', rating: 91));

      expect(find.byType(RatingTag), findsOneWidget);
      expect(
        tester.getSize(find.byType(PosterCard)).height,
        PosterCard.heightFor(PosterCard.defaultWidth),
      );
    });
  });

  testWidgets('a footer adds exactly the height it reserves', (tester) async {
    await pump(
      tester,
      const PosterCard(title: 'Frieren', caption: 'Ep 12 of 28', footer: SizedBox()),
    );

    expect(
      tester.getSize(find.byType(PosterCard)).height,
      PosterCard.heightFor(PosterCard.defaultWidth, withFooter: true),
    );
  });
}
