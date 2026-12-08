import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/progress_unit.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/core/theme/nexus_spacing.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/poster_card.dart';
import 'package:nexus_library/src/core/ui/rating_tag.dart';
import 'package:nexus_library/src/features/catalog/domain/achievement.dart';
import 'package:nexus_library/src/features/catalog/data/catalog_api.dart';
import 'package:nexus_library/src/features/catalog/domain/studio_works.dart';
import 'package:nexus_library/src/features/catalog/domain/filter_field.dart';
import 'package:nexus_library/src/features/catalog/domain/discover_filters.dart';
import 'package:nexus_library/src/features/catalog/domain/browse_page.dart';
import 'package:nexus_library/src/features/catalog/domain/browse_shelf.dart';
import 'package:nexus_library/src/features/catalog/domain/media_detail.dart';
import 'package:nexus_library/src/features/catalog/domain/search_result.dart';
import 'package:nexus_library/src/features/home/data/module_store.dart';
import 'package:nexus_library/src/features/home/presentation/home_screen.dart';
import 'package:nexus_library/src/features/home/presentation/widgets/shelf_carousel.dart';
import 'package:nexus_library/src/features/library/data/entries_api.dart';
import 'package:nexus_library/src/features/library/domain/entry_update.dart';
import 'package:nexus_library/src/features/library/domain/track_request.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';
import 'package:nexus_library/src/routing/app_routes.dart';

TrackedItem _entry(
  int id, {
  required String title,
  MediaType mediaType = MediaType.anime,
  TrackingStatus status = TrackingStatus.inProgress,
  String? externalId,
  int? progressCurrent = 22,
  int? progressMax = 28,
  ProgressUnit? progressUnit = ProgressUnit.episodes,
  int? rating,
  Map<String, dynamic> metadata = const <String, dynamic>{},
}) => TrackedItem(
  id: id,
  mediaType: mediaType,
  source: Source.anilist,
  externalId: externalId ?? '$id',
  title: title,
  status: status,
  isFavourite: false,
  progressCurrent: progressCurrent,
  progressMax: progressMax,
  progressUnit: progressUnit,
  rating: rating,
  metadata: metadata,
);

class _FakeEntriesApi implements EntriesApi {
  _FakeEntriesApi(this.entries);

  List<TrackedItem> entries;
  final List<(int, int?)> updates = <(int, int?)>[];
  final List<(int, TrackingStatus?)> statuses = <(int, TrackingStatus?)>[];
  bool refuses = false;

  @override
  Future<List<TrackedItem>> list() async => entries;

  @override
  Future<TrackedItem> get(int entryId) => throw UnimplementedError();

  @override
  Future<TrackedItem> track(TrackRequest request) => throw UnimplementedError();

  @override
  Future<TrackedItem> update(int entryId, EntryUpdate change) async {
    updates.add((entryId, change.progressCurrent));
    statuses.add((entryId, change.status));
    if (refuses) {
      throw const NetworkFailure('offline');
    }
    final before = entries.firstWhere((e) => e.id == entryId);
    final saved = _entry(
      entryId,
      title: before.title,
      mediaType: before.mediaType,
      externalId: before.externalId,
      status: change.status ?? before.status,
      progressCurrent: change.progressCurrent,
      progressMax: before.progressMax,
      progressUnit: before.progressUnit,
      rating: before.rating,
    );
    entries = [for (final e in entries) e.id == entryId ? saved : e];
    return saved;
  }

  @override
  Future<void> delete(int entryId) => throw UnimplementedError();

  @override
  Future<List<TrackedItem>> reorderFavourites(List<int> entryIds) =>
      throw UnimplementedError();
}

/// One trending row, holding a title the reader already has and one they do not.
class _FakeCatalogApi implements CatalogApi {
  @override
  Future<List<Achievement>> achievements({required Source source, required String externalId}) async =>
      const <Achievement>[];
  @override
  Future<List<BrowseShelf>> shelves(MediaType mediaType) async =>
      const <BrowseShelf>[
        BrowseShelf(
          id: 'trending',
          label: 'Trending now',
          onHome: true,
          onBrowse: true,
        ),
      ];

  @override
  Future<BrowsePage> browse({
    required MediaType mediaType,
    required String shelf,
    int page = 1,
  }) async => BrowsePage(
    items: <SearchResult>[
      SearchResult(
        mediaType: mediaType,
        source: Source.anilist,
        externalId: 'finished-${mediaType.wire}',
        title: 'Finished ${mediaType.wire}',
      ),
      SearchResult(
        mediaType: mediaType,
        source: Source.anilist,
        externalId: 'unseen-${mediaType.wire}',
        title: 'Unseen ${mediaType.wire}',
      ),
    ],
  );

  @override
  Future<List<SearchResult>> search({
    required MediaType mediaType,
    required String query,
  }) => throw UnimplementedError();

  @override
  Future<MediaDetail> media({
    required Source source,
    required String externalId,
  }) => throw UnimplementedError();

  @override
  Future<List<FilterField>> filters(MediaType mediaType) => throw UnimplementedError();

  @override
  Future<BrowsePage> discover({
    required MediaType mediaType,
    required DiscoverFilters filters,
    int page = 1,
  }) => throw UnimplementedError();

  @override
  Future<StudioWorks> studioWorks({
    required Source source,
    required String studioId,
    int page = 1,
  }) => throw UnimplementedError();
}

class _FakeModuleStore implements ModuleStore {
  _FakeModuleStore([this.slug = 'anime']);

  final String slug;

  @override
  Future<String?> read() async => slug;

  @override
  Future<void> write(String slug) async {}
}

void main() {
  late _FakeEntriesApi api;

  Future<void> pump(
    WidgetTester tester,
    List<TrackedItem> entries, {
    String module = 'anime',
  }) async {
    api = _FakeEntriesApi(entries);
    // A phone's width, and tall enough that every shelf builds; a real phone scrolls to the
    // lower ones.
    tester.view.physicalSize = const Size(402, 8000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          entriesApiProvider.overrideWithValue(api),
          catalogApiProvider.overrideWithValue(_FakeCatalogApi()),
          moduleStoreProvider.overrideWithValue(_FakeModuleStore(module)),
        ],
        child: MaterialApp.router(
          theme: NexusTheme.light(),
          routerConfig: GoRouter(
            routes: <RouteBase>[
              GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
              GoRoute(
                path: AppRoute.media.path,
                name: AppRoute.media.name,
                builder: (context, state) => Text('media ${state.pathParameters['externalId']}'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder cardOf(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(PosterCard));

  testWidgets('a card the reader is partway through steps its count', (
    tester,
  ) async {
    await pump(tester, <TrackedItem>[_entry(1, title: 'Frieren')]);

    expect(
      find.descendant(of: cardOf('Frieren'), matching: find.text('22/28')),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(of: cardOf('Frieren'), matching: find.text('+ Ep')),
    );
    await tester.pump();

    // The shelves stay on screen while the write lands; no spinner in their place.
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pumpAndSettle();

    expect(api.updates, <(int, int?)>[(1, 23)]);
    expect(
      find.descendant(of: cardOf('Frieren'), matching: find.text('23/28')),
      findsOneWidget,
    );
  });

  testWidgets('a film has no count, so it offers the one move it has', (tester) async {
    await pump(
      tester,
      <TrackedItem>[
        _entry(
          7,
          title: 'Dune: Part Two',
          mediaType: MediaType.movie,
          progressCurrent: null,
          progressMax: null,
          progressUnit: null,
          rating: 91,
        ),
      ],
      module: 'film',
    );

    final card = cardOf('Dune: Part Two');
    // Nothing to count, so the reader's own score takes that line instead.
    expect(find.descendant(of: card, matching: find.text('9.1')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('+ Ep')), findsNothing);

    await tester.tap(find.descendant(of: card, matching: find.text('Watched')));
    await tester.pumpAndSettle();

    expect(api.statuses, <(int, TrackingStatus?)>[(7, TrackingStatus.completed)]);
  });

  testWidgets('a game with no playtime is not offered "Watched"', (tester) async {
    await pump(
      tester,
      <TrackedItem>[
        _entry(
          8,
          title: 'Hades II',
          mediaType: MediaType.game,
          progressCurrent: null,
          progressMax: null,
          progressUnit: null,
        ),
      ],
      module: 'games',
    );

    expect(find.descendant(of: cardOf('Hades II'), matching: find.text('Watched')), findsNothing);
  });

  testWidgets('a card opens its title, and the step button does not', (tester) async {
    await pump(tester, <TrackedItem>[_entry(1, title: 'Frieren')]);

    await tester.tap(find.descendant(of: cardOf('Frieren'), matching: find.text('+ Ep')));
    await tester.pumpAndSettle();
    expect(find.textContaining('media '), findsNothing);

    await tester.tap(find.text('Frieren'));
    await tester.pumpAndSettle();
    expect(find.textContaining('media '), findsOneWidget);
  });

  testWidgets('a reading shelf steps chapters', (tester) async {
    await pump(tester, <TrackedItem>[
      _entry(
        3,
        title: 'Berserk',
        mediaType: MediaType.manga,
        progressCurrent: 364,
        progressMax: 374,
        progressUnit: ProgressUnit.chapters,
      ),
    ]);

    expect(
      find.descendant(of: cardOf('Berserk'), matching: find.text('+ Ch')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: cardOf('Berserk'), matching: find.text('364/374')),
      findsOneWidget,
    );
  });

  testWidgets('a finished count has nothing left to step', (tester) async {
    await pump(tester, <TrackedItem>[
      _entry(1, title: 'Caught up', progressCurrent: 28),
    ]);

    expect(find.text('+ Ep'), findsNothing);
    expect(find.text('28/28'), findsOneWidget);
  });

  testWidgets('says so when the step is refused, and leaves the count', (
    tester,
  ) async {
    await pump(tester, <TrackedItem>[_entry(1, title: 'Frieren')]);
    api.refuses = true;

    await tester.tap(find.text('+ Ep'));
    await tester.pumpAndSettle();

    expect(find.text('Could not save that. Try again.'), findsOneWidget);
    expect(find.text('22/28'), findsOneWidget);
  });

  testWidgets(
    'catalogue cards carry no footer, and every card on a shelf is one size',
    (tester) async {
      await pump(tester, <TrackedItem>[
        _entry(1, title: 'Frieren'),
        _entry(2, title: 'Vinland Saga', progressUnit: ProgressUnit.pages),
      ]);

      expect(
        find.descendant(
          of: cardOf('Unseen ANIME'),
          matching: find.textContaining('+'),
        ),
        findsNothing,
      );
      expect(
        tester.getSize(cardOf('Frieren')).height,
        tester.getSize(cardOf('Vinland Saga')).height,
      );
      expect(
        tester.getSize(cardOf('Frieren')),
        Size(
          PosterCard.defaultWidth,
          PosterCard.heightFor(PosterCard.defaultWidth, withFooter: true),
        ),
      );
      expect(
        tester.getSize(cardOf('Unseen ANIME')).height,
        PosterCard.heightFor(PosterCard.defaultWidth),
      );
    },
  );

  testWidgets('covers are badged with the reader own status, and only theirs', (
    tester,
  ) async {
    await pump(tester, <TrackedItem>[
      _entry(1, title: 'Frieren'),
      _entry(
        2,
        title: 'Finished',
        status: TrackingStatus.completed,
        externalId: 'finished-ANIME',
      ),
    ]);

    StatusBadge? badgeOn(String title) => tester
        .widgetList<StatusBadge>(
          find.descendant(
            of: cardOf(title),
            matching: find.byType(StatusBadge),
          ),
        )
        .firstOrNull;

    expect(badgeOn('Finished ANIME')?.status, TrackingStatus.completed);
    expect(badgeOn('Unseen ANIME'), isNull);
  });

  testWidgets(
    'airing and watching covers go unbadged; reading keeps its badge',
    (tester) async {
      final airsAt =
          DateTime.now().add(const Duration(hours: 3)).millisecondsSinceEpoch ~/
          1000;
      await pump(tester, <TrackedItem>[
        _entry(
          1,
          title: 'Counting down',
          metadata: <String, dynamic>{
            'nextEpisode': <String, dynamic>{'episode': 23, 'airingAt': airsAt},
          },
        ),
        _entry(2, title: 'Frieren'),
        _entry(
          3,
          title: 'Berserk',
          mediaType: MediaType.manga,
          progressUnit: ProgressUnit.chapters,
        ),
      ]);

      Finder badgeOn(String title) => find.descendant(
        of: cardOf(title),
        matching: find.byType(StatusBadge),
      );

      expect(badgeOn('Counting down'), findsNothing);
      expect(badgeOn('Frieren'), findsNothing);
      expect(
        tester.widget<StatusBadge>(badgeOn('Berserk')).status,
        TrackingStatus.inProgress,
      );
    },
  );

  testWidgets('home cards show no rating', (tester) async {
    await pump(tester, <TrackedItem>[_entry(1, title: 'Frieren', rating: 91)]);

    expect(find.byType(RatingTag), findsNothing);
  });

  group('the reader own shelves', () {
    final watching = <TrackedItem>[
      for (var id = 1; id <= 7; id++) _entry(id, title: 'Show $id'),
    ];

    Finder shelfOf(String title) =>
        find.ancestor(of: cardOf(title), matching: find.byType(ShelfCarousel));

    testWidgets('run two rows deep, filled a column at a time', (
      tester,
    ) async {
      await pump(tester, watching);

      final first = tester.getTopLeft(cardOf('Show 1'));
      expect(first.dx, NexusSpacing.screenMargin);
      expect(tester.getTopLeft(cardOf('Show 2')).dx, first.dx);
      expect(
        tester.getTopLeft(cardOf('Show 2')).dy -
            tester.getBottomLeft(cardOf('Show 1')).dy,
        PosterCard.gridRowGap,
      );
      expect(tester.getTopLeft(cardOf('Show 3')).dy, first.dy);
      expect(
        tester.getTopLeft(cardOf('Show 3')).dx,
        first.dx + PosterCard.defaultWidth + NexusSpacing.sm,
      );
    });

    testWidgets('scroll the rest into view sideways', (tester) async {
      await pump(tester, watching);

      final row = tester.widget<ListView>(
        find.descendant(of: shelfOf('Show 1'), matching: find.byType(ListView)),
      );
      expect(row.scrollDirection, Axis.horizontal);

      await tester.dragUntilVisible(
        cardOf('Show 7'),
        find.descendant(of: shelfOf('Show 1'), matching: find.byType(ListView)),
        const Offset(-200, 0),
      );
      expect(cardOf('Show 7'), findsOneWidget);
    });

    testWidgets('stay one row deep while there is only one title', (
      tester,
    ) async {
      await pump(tester, <TrackedItem>[_entry(1, title: 'Show 1')]);

      final row = find.descendant(of: shelfOf('Show 1'), matching: find.byType(ListView));
      expect(tester.getSize(row).height, tester.getSize(cardOf('Show 1')).height);
    });

    testWidgets('leave the catalogue rows as sideways carousels', (
      tester,
    ) async {
      await pump(tester, watching);

      final row = tester.widget<ListView>(
        find.descendant(
          of: shelfOf('Unseen ANIME'),
          matching: find.byType(ListView),
        ),
      );
      expect(row.scrollDirection, Axis.horizontal);
      expect(
        tester.getSize(cardOf('Unseen ANIME')).width,
        PosterCard.defaultWidth,
      );
    });

    testWidgets('a game counts its playtime in hours, with no step', (
      tester,
    ) async {
      await pump(tester, <TrackedItem>[
        _entry(
          1,
          title: 'A game',
          mediaType: MediaType.anime,
          progressCurrent: 11460,
          progressMax: null,
          progressUnit: ProgressUnit.minutes,
        ),
      ]);

      // Once, in the footer. The caption would have said the same words, so it gives way.
      expect(
        find.descendant(of: cardOf('A game'), matching: find.text('191 h')),
        findsOneWidget,
      );
      expect(find.text('+ Ep'), findsNothing);
    });

    testWidgets('a game with a score puts it where the repeated figure was', (tester) async {
      await pump(tester, <TrackedItem>[
        _entry(
          1,
          title: 'A game',
          progressCurrent: 11460,
          progressMax: null,
          progressUnit: ProgressUnit.minutes,
          rating: 94,
        ),
      ]);

      final card = cardOf('A game');
      expect(find.descendant(of: card, matching: find.text('191 h')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('9.4')), findsOneWidget);
    });
  });
}
