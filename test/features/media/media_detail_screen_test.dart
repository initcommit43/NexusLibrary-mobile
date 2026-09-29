import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/catalog/data/catalog_api.dart';
import 'package:nexus_library/src/features/catalog/domain/media_detail.dart';
import 'package:nexus_library/src/features/library/data/entries_api.dart';
import 'package:nexus_library/src/features/library/domain/entry_update.dart';
import 'package:nexus_library/src/features/library/domain/track_request.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';
import 'package:nexus_library/src/features/media/presentation/media_detail_screen.dart';
import 'package:nexus_library/src/features/media/presentation/widgets/detail_head.dart';
import 'package:nexus_library/src/features/media/presentation/widgets/stats_tab.dart';
import 'package:nexus_library/src/routing/app_routes.dart';

import '../catalog/catalog_fakes.dart';
import '../catalog/detail_fixtures.dart';

class _FakeEntriesApi implements EntriesApi {
  _FakeEntriesApi(this.entries);

  List<TrackedItem> entries;
  final List<EntryUpdate> updates = <EntryUpdate>[];

  @override
  Future<List<TrackedItem>> list() async => entries;

  @override
  Future<TrackedItem> update(int entryId, EntryUpdate change) async {
    updates.add(change);
    return readerEntry(favourite: change.isFavourite ?? false);
  }

  @override
  Future<TrackedItem> get(int entryId) => throw UnimplementedError();

  @override
  Future<TrackedItem> track(TrackRequest request) => throw UnimplementedError();

  @override
  Future<void> delete(int entryId) => throw UnimplementedError();

  @override
  Future<List<TrackedItem>> reorderFavourites(List<int> entryIds) => throw UnimplementedError();
}

void main() {
  late _FakeEntriesApi entries;

  /// A viewport tall enough that nothing a test taps is below the fold.
  void tallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(402, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> pump(
    WidgetTester tester, {
    MediaDetail? media,
    List<TrackedItem> library = const <TrackedItem>[],
  }) async {
    tallScreen(tester);
    entries = _FakeEntriesApi(library);
    final catalog = FakeCatalogApi(
      titles: <String, MediaDetail>{'ANILIST/1': ?media},
    );

    final router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, state) =>
              const MediaDetailScreen(source: Source.anilist, externalId: '1'),
        ),
        GoRoute(
          path: AppRoute.studio.path,
          name: AppRoute.studio.name,
          builder: (context, state) =>
              Text('studio ${state.pathParameters['source']} ${state.pathParameters['studioId']}'),
        ),
        GoRoute(
          path: AppRoute.media.path,
          name: AppRoute.media.name,
          builder: (context, state) =>
              Text('media ${state.pathParameters['source']} ${state.pathParameters['externalId']}'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogApiProvider.overrideWithValue(catalog),
          entriesApiProvider.overrideWithValue(entries),
        ],
        child: MaterialApp.router(theme: NexusTheme.light(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the title, its format and its figures', (tester) async {
    await pump(tester, media: reZero());

    // Once as the heading, once more as the English title under Information.
    expect(find.text('Re:ZERO -Starting Life in Another World- Season 4'), findsNWidgets(2));
    expect(find.text('TV'), findsOneWidget);
    expect(find.text('AVERAGE SCORE'), findsOneWidget);
    expect(find.text('140,045'), findsOneWidget);
    expect(find.text('Information'), findsOneWidget);
  });

  testWidgets('offers no status and no heart for a title the reader is not tracking', (
    tester,
  ) async {
    await pump(tester, media: reZero());

    expect(find.text('Watching'), findsNothing);
    expect(find.byKey(const Key('favourite')), findsNothing);
  });

  testWidgets("shows the reader's status and heart, and the heart saves", (tester) async {
    final entry = readerEntry();
    await pump(tester, media: reZero(entry: entry), library: <TrackedItem>[entry]);

    expect(find.text('Watching'), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.heart), findsOneWidget);

    await tester.tap(find.byKey(const Key('favourite')));
    await tester.pumpAndSettle();

    expect(entries.updates.single.isFavourite, isTrue);
    expect(find.byIcon(CupertinoIcons.heart_fill), findsOneWidget);
  });

  testWidgets('a producers row opens to one per line, each leading to its studio', (
    tester,
  ) async {
    await pump(tester, media: reZero());

    expect(find.text('KADOKAWA, AT-X'), findsOneWidget);

    await tester.tap(find.text('Producers'));
    await tester.pumpAndSettle();

    expect(find.text('KADOKAWA, AT-X'), findsNothing);
    expect(find.text('KADOKAWA'), findsOneWidget);
    expect(find.text('AT-X'), findsOneWidget);

    await tester.tap(find.text('KADOKAWA'));
    await tester.pumpAndSettle();

    expect(find.text('studio ANILIST 111'), findsOneWidget);
  });

  testWidgets('holds spoiler tags back until asked', (tester) async {
    await pump(tester, media: reZero());

    expect(find.text('Isekai'), findsOneWidget);
    expect(find.text('Time Loop'), findsNothing);

    await tester.tap(find.text('Show spoilers'));
    await tester.pumpAndSettle();

    expect(find.text('Time Loop'), findsOneWidget);
  });

  testWidgets('the switch moves between people, related and stats', (tester) async {
    await pump(tester, media: reZero());

    await tester.tap(find.byKey(const ValueKey<DetailTab>(DetailTab.people)));
    await tester.pumpAndSettle();
    expect(find.text('Staff'), findsOneWidget);
    expect(find.text('Tappei Nagatsuki'), findsOneWidget);
    expect(find.text('Yuusuke Kobayashi'), findsOneWidget);
    expect(find.text('Information'), findsNothing);

    await tester.tap(find.byKey(const ValueKey<DetailTab>(DetailTab.related)));
    await tester.pumpAndSettle();
    expect(find.text('Prequel · TV'), findsOneWidget);
    // The printed spin-off belongs to the manga side and is not on the anime's page.
    expect(find.text('A printed spin-off'), findsNothing);

    await tester.tap(find.byKey(const ValueKey<DetailTab>(DetailTab.stats)));
    await tester.pumpAndSettle();
    expect(find.text('#3 Highest rated all time'), findsOneWidget);
    expect(find.text('Status distribution'), findsOneWidget);
    expect(find.text('Score distribution'), findsOneWidget);
  });

  testWidgets('drops a tab the title has nothing behind', (tester) async {
    // A book: no relations, no recommendations, no rankings and no distributions. Only the
    // authors carry it, so Info and People are all that is left.
    await pump(tester, media: reZero(detail: const <String, dynamic>{}));

    expect(find.byKey(const ValueKey<DetailTab>(DetailTab.info)), findsOneWidget);
    expect(find.byKey(const ValueKey<DetailTab>(DetailTab.related)), findsNothing);
    expect(find.byKey(const ValueKey<DetailTab>(DetailTab.stats)), findsNothing);
    // The way into the sheet is not a tab and stays wherever the tabs end.
    expect(find.byKey(const Key('edit-segment')), findsOneWidget);
  });

  testWidgets('a related title opens its own page', (tester) async {
    await pump(tester, media: reZero());
    await tester.tap(find.byKey(const ValueKey<DetailTab>(DetailTab.related)));
    await tester.pumpAndSettle();

    // The source novel leads the row, so it is the one on screen.
    await tester.tap(find.text('Source · Novel'));
    await tester.pumpAndSettle();

    expect(find.text('media ANILIST 1'), findsOneWidget);
  });

  testWidgets('the edit icon never takes the selection', (tester) async {
    await pump(tester, media: reZero());

    await tester.tap(find.byKey(const Key('edit-segment')));
    await tester.pumpAndSettle();

    expect(find.text('Information'), findsOneWidget);
  });

  testWidgets("the edit icon opens the sheet for the reader's entry", (tester) async {
    final entry = readerEntry();
    await pump(tester, media: reZero(entry: entry), library: <TrackedItem>[entry]);

    await tester.tap(find.byKey(const Key('edit-segment')));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Save'), findsOneWidget);
  });

  testWidgets('the edit icon opens the same sheet for a title they are not tracking', (
    tester,
  ) async {
    await pump(tester, media: reZero());

    await tester.tap(find.byKey(const Key('edit-segment')));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Save'), findsOneWidget);
    // Nothing to delete from a library the title is not in.
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('the status distribution is one row that scrolls sideways', (tester) async {
    await pump(tester, media: reZero());
    await tester.tap(find.byKey(const ValueKey<DetailTab>(DetailTab.stats)));
    await tester.pumpAndSettle();

    final legend = find.byKey(const Key('status-legend'));
    expect(tester.widget<SingleChildScrollView>(legend).scrollDirection, Axis.horizontal);

    final labels = <String>['Current', 'Planning', 'Completed', 'Dropped', 'Paused'];
    final rows = labels.map((label) => tester.getTopLeft(find.text(label)).dy).toSet();
    expect(rows, hasLength(1), reason: 'every status sits on the same line');

    // Five statuses are wider than the phone, so the last one starts past the edge.
    expect(tester.getTopLeft(find.text('Paused')).dx, greaterThan(402));

    final before = tester.getTopLeft(find.text('Current')).dx;
    await tester.drag(legend, const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Current')).dx, lessThan(before));
  });

  test('colours the in-progress band whichever word its source uses for it', () {
    // AniList says CURRENT and Open Library says IN_PROGRESS. A book drew that band in the
    // muted fallback colour because only the first was mapped.
    expect(
      StatusDistribution.colours['IN_PROGRESS'],
      StatusDistribution.colours['CURRENT'],
    );
    expect(StatusDistribution.colours['IN_PROGRESS'], isNotNull);
  });

  testWidgets('the status bar draws each status at its full height', (tester) async {
    await pump(tester, media: reZero());
    await tester.tap(find.byKey(const ValueKey<DetailTab>(DetailTab.stats)));
    await tester.pumpAndSettle();

    final segments = find.descendant(
      of: find.byType(ClipRRect),
      matching: find.byType(ColoredBox),
    );
    expect(segments, findsWidgets);
    for (final segment in segments.evaluate()) {
      expect((segment.renderObject! as RenderBox).size.height, 8);
    }
  });

  testWidgets('the stats strip scrolls sideways rather than wrapping', (tester) async {
    await pump(tester, media: reZero());

    final strip = find.byKey(const Key('stats-strip'));
    expect(tester.widget<SingleChildScrollView>(strip).scrollDirection, Axis.horizontal);

    final before = tester.getTopLeft(find.text('AVERAGE SCORE')).dx;
    await tester.drag(strip, const Offset(-200, 0));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('AVERAGE SCORE')).dx, lessThan(before));
  });

  testWidgets("says what went wrong when the title can't be read", (tester) async {
    await pump(tester);

    expect(find.text('No such title.'), findsOneWidget);
  });
}
