import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/progress_unit.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/poster_card.dart';
import 'package:nexus_library/src/core/ui/rating_tag.dart';
import 'package:nexus_library/src/features/home/data/module_store.dart';
import 'package:nexus_library/src/features/library/data/entries_api.dart';
import 'package:nexus_library/src/features/library/data/view_mode_store.dart';
import 'package:nexus_library/src/features/library/domain/library_view.dart';
import 'package:nexus_library/src/features/library/domain/entry_update.dart';
import 'package:nexus_library/src/features/library/domain/track_request.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';
import 'package:nexus_library/src/features/library/presentation/library_screen.dart';
import 'package:nexus_library/src/features/library/presentation/widgets/library_row.dart';
import 'package:nexus_library/src/routing/app_routes.dart';

import 'library_fakes.dart';

TrackedItem _entry(
  int id, {
  required String title,
  MediaType mediaType = MediaType.anime,
  TrackingStatus status = TrackingStatus.inProgress,
  int? progressCurrent = 12,
  int? progressMax = 28,
  int? rating,
}) => TrackedItem(
  id: id,
  mediaType: mediaType,
  source: Source.anilist,
  externalId: '$id',
  title: title,
  status: status,
  isFavourite: false,
  progressCurrent: progressCurrent,
  progressMax: progressMax,
  progressUnit: ProgressUnit.episodes,
  rating: rating,
);

class _FakeEntriesApi implements EntriesApi {
  _FakeEntriesApi(this.entries);

  final List<TrackedItem> entries;

  @override
  Future<List<TrackedItem>> list() async => entries;

  @override
  Future<TrackedItem> get(int entryId) => throw UnimplementedError();

  @override
  Future<TrackedItem> track(TrackRequest request) => throw UnimplementedError();

  @override
  Future<TrackedItem> update(int entryId, EntryUpdate change) => throw UnimplementedError();

  @override
  Future<void> delete(int entryId) => throw UnimplementedError();

  @override
  Future<List<TrackedItem>> reorderFavourites(List<int> entryIds) =>
      throw UnimplementedError();
}

class _FakeModuleStore implements ModuleStore {
  _FakeModuleStore(this.stored);

  String? stored;

  @override
  Future<String?> read() async => stored;

  @override
  Future<void> write(String slug) async => stored = slug;
}

void main() {
  late FakeViewModeStore views;

  setUp(() => views = FakeViewModeStore());

  Future<void> pump(
    WidgetTester tester, {
    required List<TrackedItem> entries,
    String module = 'anime',
    LibraryView? view,
  }) async {
    views.stored = view;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          entriesApiProvider.overrideWithValue(_FakeEntriesApi(entries)),
          moduleStoreProvider.overrideWithValue(_FakeModuleStore(module)),
          viewModeStoreProvider.overrideWithValue(views),
        ],
        child: MaterialApp.router(
          theme: NexusTheme.light(),
          routerConfig: GoRouter(
            routes: <RouteBase>[
              GoRoute(path: '/', builder: (context, state) => const LibraryScreen()),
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

  final library = <TrackedItem>[
    _entry(1, title: 'Frieren'),
    _entry(2, title: 'Vinland Saga', status: TrackingStatus.completed),
    _entry(3, title: 'Berserk', mediaType: MediaType.manga),
  ];

  testWidgets('a cover opens its title, in the grid and in the list', (tester) async {
    for (final view in LibraryView.values) {
      await pump(tester, entries: library, view: view);

      await tester.tap(find.text('Frieren'));
      await tester.pumpAndSettle();

      expect(find.textContaining('media '), findsOneWidget, reason: '$view');
    }
  });

  testWidgets('shows the shelves in order, with their counts', (tester) async {
    await pump(tester, entries: library);

    expect(find.text('All'), findsOneWidget);
    expect(find.text('Planned'), findsOneWidget);
    expect(find.text('Watching'), findsOneWidget);
    // Two anime; the manga belongs to the other half of the module.
    expect(find.text('2'), findsWidgets);
  });

  testWidgets('opens on the module first medium and holds only that one', (tester) async {
    await pump(tester, entries: library);

    expect(find.text('Frieren'), findsOneWidget);
    expect(find.text('Vinland Saga'), findsOneWidget);
    expect(find.text('Berserk'), findsNothing);
  });

  testWidgets('switching medium changes what is on the shelf', (tester) async {
    await pump(tester, entries: library);

    await tester.tap(find.text('Manga'));
    await tester.pumpAndSettle();

    expect(find.text('Berserk'), findsOneWidget);
    expect(find.text('Frieren'), findsNothing);
  });

  testWidgets('a chip narrows the shelf to one status', (tester) async {
    await pump(tester, entries: library);

    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();

    expect(find.text('Vinland Saga'), findsOneWidget);
    expect(find.text('Frieren'), findsNothing);
  });

  group('the search field', () {
    testWidgets('stays out of the way until the list is pulled past its top', (tester) async {
      await pump(tester, entries: library);

      expect(find.text('Search your library'), findsNothing);
    });

    testWidgets('comes out when the list is pulled down', (tester) async {
      await pump(tester, entries: library);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 220));
      await tester.pumpAndSettle();

      expect(find.text('Search your library'), findsOneWidget);
    });

    testWidgets('narrows the shelf to what was typed', (tester) async {
      await pump(tester, entries: library);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 220));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'vin');
      await tester.pumpAndSettle();

      expect(find.text('Vinland Saga'), findsOneWidget);
      expect(find.text('Frieren'), findsNothing);
    });

    testWidgets('says so when nothing matches', (tester) async {
      await pump(tester, entries: library);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 220));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pumpAndSettle();

      expect(find.textContaining('Nothing here matches'), findsOneWidget);
    });

    testWidgets('clearing it puts the field away and brings the shelf back', (tester) async {
      await pump(tester, entries: library);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 220));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'vin');
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(CupertinoIcons.xmark_circle_fill));
      await tester.pumpAndSettle();

      expect(find.text('Search your library'), findsNothing);
      expect(find.text('Frieren'), findsOneWidget);
    });
  });

  testWidgets('opens on the grid, with no rows drawn', (tester) async {
    await pump(tester, entries: library);

    expect(find.byType(LibraryRow), findsNothing);
    expect(find.byIcon(CupertinoIcons.list_bullet), findsOneWidget);
  });

  testWidgets('the toggle switches the shelf to rows and remembers it', (tester) async {
    await pump(tester, entries: library);

    await tester.tap(find.byIcon(CupertinoIcons.list_bullet));
    await tester.pumpAndSettle();

    // Two anime on the shelf; the manga belongs to the other half of the module.
    expect(find.byType(LibraryRow), findsNWidgets(2));
    expect(views.stored, LibraryView.list);
    // And the icon now offers the way back.
    expect(find.byIcon(CupertinoIcons.square_grid_2x2), findsOneWidget);
  });

  testWidgets('opens straight into rows for a reader who left it there', (tester) async {
    await pump(tester, entries: library, view: LibraryView.list);

    expect(find.byType(LibraryRow), findsNWidgets(2));
  });

  testWidgets('a row carries the title and where the reader left off', (tester) async {
    await pump(tester, entries: library, view: LibraryView.list);

    final row = tester.widget<LibraryRow>(
      find.ancestor(of: find.text('Frieren'), matching: find.byType(LibraryRow)),
    );

    expect(row.title, 'Frieren');
    expect(row.caption, 'Ep 12 of 28');
    expect(row.progress, closeTo(12 / 28, 0.001));
  });

  testWidgets('every row is the same height, whatever its title does', (tester) async {
    await pump(tester, entries: library, view: LibraryView.list);

    final heights = tester
        .widgetList<LibraryRow>(find.byType(LibraryRow))
        .map((_) => LibraryRow.height)
        .toSet();
    for (final size in tester.widgetList<SizedBox>(
      find.descendant(of: find.byType(LibraryRow), matching: find.byType(SizedBox)),
    )) {
      if (size.height == LibraryRow.height) heights.add(size.height!);
    }

    expect(heights, <double>{LibraryRow.height});
  });

  testWidgets('a title with no known length still draws its track', (tester) async {
    await pump(
      tester,
      entries: <TrackedItem>[_entry(9, title: 'Ongoing', progressMax: null)],
      view: LibraryView.list,
    );

    final row = tester.widget<LibraryRow>(find.byType(LibraryRow));
    expect(row.progress, isNull);
    expect(find.byType(LibraryRow), findsOneWidget);
  });

  group('the rating', () {
    final rated = <TrackedItem>[
      _entry(1, title: 'Frieren', rating: 91),
      _entry(2, title: 'Unrated'),
    ];

    Finder ratingOn(String title, Type holder) => find.descendant(
      of: find.ancestor(of: find.text(title), matching: find.byType(holder)),
      matching: find.byType(RatingTag),
    );

    testWidgets('closes the progress line of a card, out of ten', (tester) async {
      await pump(tester, entries: rated);

      expect(ratingOn('Frieren', PosterCard), findsOneWidget);
      expect(find.text('9.1'), findsOneWidget);
      expect(ratingOn('Unrated', PosterCard), findsNothing);
    });

    testWidgets('closes the progress line of a row too', (tester) async {
      await pump(tester, entries: rated, view: LibraryView.list);

      expect(ratingOn('Frieren', LibraryRow), findsOneWidget);
      expect(find.text('9.1'), findsOneWidget);
      expect(ratingOn('Unrated', LibraryRow), findsNothing);
    });

    testWidgets('stays on the cards while the library is searched', (tester) async {
      await pump(tester, entries: rated);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Frier');
      await tester.pumpAndSettle();

      expect(find.byIcon(CupertinoIcons.list_bullet), findsOneWidget);
      expect(ratingOn('Frieren', PosterCard), findsOneWidget);
    });

    testWidgets('the library draws no status badges; its chips already say it', (tester) async {
      await pump(tester, entries: rated);

      expect(find.byType(StatusBadge), findsNothing);
    });
  });
}
