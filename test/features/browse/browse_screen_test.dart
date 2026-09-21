import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/poster_card.dart';
import 'package:nexus_library/src/features/browse/presentation/browse_screen.dart';
import 'package:nexus_library/src/features/browse/presentation/widgets/ranked_shelf.dart';
import 'package:nexus_library/src/features/catalog/domain/achievement.dart';
import 'package:nexus_library/src/features/catalog/data/catalog_api.dart';
import 'package:nexus_library/src/features/catalog/domain/studio_works.dart';
import 'package:nexus_library/src/features/catalog/domain/browse_page.dart';
import 'package:nexus_library/src/features/catalog/domain/browse_shelf.dart';
import 'package:nexus_library/src/features/catalog/domain/discover_filters.dart';
import 'package:nexus_library/src/features/catalog/domain/filter_field.dart';
import 'package:nexus_library/src/features/catalog/domain/media_detail.dart';
import 'package:nexus_library/src/features/catalog/domain/search_result.dart';
import 'package:nexus_library/src/features/home/data/module_store.dart';

SearchResult _hit(String title, MediaType mediaType) => SearchResult(
  mediaType: mediaType,
  source: Source.anilist,
  externalId: title,
  title: title,
  releaseDate: DateTime.utc(2024),
  facets: const <String, dynamic>{'episodes': 12, 'score': 88, 'format': 'TV'},
);

/// Answers the way the AniList adapter does: a carousel, the top 100, and a home-only row
/// that browse must leave out.
class _FakeCatalogApi implements CatalogApi {
  @override
  Future<List<Achievement>> achievements({required Source source, required String externalId}) async =>
      const <Achievement>[];
  final List<String> shelvesAsked = <String>[];
  final List<DiscoverFilters> discovered = <DiscoverFilters>[];

  @override
  Future<List<BrowseShelf>> shelves(MediaType mediaType) async {
    shelvesAsked.add(mediaType.wire);
    return const <BrowseShelf>[
      BrowseShelf(id: 'trending', label: 'Trending now', onHome: true, onBrowse: true),
      BrowseShelf(id: 'top', label: 'Top 100 anime', onHome: false, onBrowse: true),
      BrowseShelf(id: 'newly-added', label: 'Newly added', onHome: true, onBrowse: false),
    ];
  }

  @override
  Future<BrowsePage> browse({
    required MediaType mediaType,
    required String shelf,
    int page = 1,
  }) async => BrowsePage(
    items: <SearchResult>[
      for (var i = 1; i <= 8; i++) _hit('$shelf ${mediaType.wire} $i', mediaType),
    ],
    hasMore: true,
  );

  @override
  Future<List<FilterField>> filters(MediaType mediaType) async => <FilterField>[
    const FilterField(id: 'q', label: 'Search', kind: FilterKind.text),
    const FilterField(
      id: 'genres',
      label: 'Genres & Tags',
      kind: FilterKind.multi,
      options: <FilterOption>[
        FilterOption(value: 'genre:Action', label: 'Action'),
        FilterOption(value: 'genre:Adventure', label: 'Adventure'),
        FilterOption(value: 'tag:Isekai', label: 'Isekai'),
      ],
    ),
    const FilterField(
      id: 'year',
      label: 'Year',
      kind: FilterKind.select,
      options: <FilterOption>[FilterOption(value: '2024', label: '2024')],
    ),
    if (mediaType == MediaType.anime)
      const FilterField(
        id: 'season',
        label: 'Season',
        kind: FilterKind.select,
        options: <FilterOption>[FilterOption(value: 'FALL', label: 'Fall')],
      ),
  ];

  @override
  Future<BrowsePage> discover({
    required MediaType mediaType,
    required DiscoverFilters filters,
    int page = 1,
  }) async {
    discovered.add(filters);
    return BrowsePage(items: <SearchResult>[_hit('Found ${filters.values}', mediaType)]);
  }

  @override
  Future<List<SearchResult>> search({required MediaType mediaType, required String query}) =>
      throw UnimplementedError();

  @override
  Future<MediaDetail> media({required Source source, required String externalId}) =>
      throw UnimplementedError();

  @override
  Future<StudioWorks> studioWorks({
    required Source source,
    required String studioId,
    int page = 1,
  }) => throw UnimplementedError();
}

class _FakeModuleStore implements ModuleStore {
  @override
  Future<String?> read() async => 'anime';

  @override
  Future<void> write(String slug) async {}
}

void main() {
  late _FakeCatalogApi api;

  setUp(() => api = _FakeCatalogApi());

  Future<void> pump(WidgetTester tester) async {
    // An iPhone 17 at its natural size, which is what the artboards are drawn on.
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogApiProvider.overrideWithValue(api),
          moduleStoreProvider.overrideWithValue(_FakeModuleStore()),
        ],
        child: MaterialApp(theme: NexusTheme.light(), home: const BrowseScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('opens on the shelves, with the filters the adapter declared', (tester) async {
    await pump(tester);

    expect(find.text('Browse'), findsOneWidget);
    expect(find.text('Anime'), findsOneWidget);
    expect(find.text('Manga'), findsOneWidget);
    expect(find.text('Genres & Tags'), findsOneWidget);
    expect(find.text('Year'), findsOneWidget);
    expect(find.text('Season'), findsOneWidget);
    // The text field is asked through the pull-down, not drawn as a control.
    expect(find.text('Search'), findsNothing);
    expect(find.byType(TextField), findsNothing);

    expect(find.text('Trending now'), findsOneWidget);
    expect(find.text('Newly added'), findsNothing);
  });

  testWidgets('every carousel offers a way to the whole shelf', (tester) async {
    await pump(tester);

    // One per carousel: the ranked list is already the whole shelf and offers none.
    expect(find.text('See all'), findsWidgets);
  });

  testWidgets('reads the top 100 down as a ranked list, five places deep', (tester) async {
    await pump(tester);
    await tester.scrollUntilVisible(
      find.text('#5'),
      300,
      scrollable: find.byWidgetPredicate(
        (widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
    );

    expect(find.byType(RankedShelf), findsOneWidget);
    expect(find.text('#1'), findsOneWidget);
    expect(find.text('#5'), findsOneWidget);
    expect(find.text('#6'), findsNothing);
    expect(find.text('88% · TV · 12 episodes · 2024'), findsNWidgets(5));
  });

  testWidgets('narrowing by genre swaps the shelves for the discover grid', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Genres & Tags'));
    await tester.pumpAndSettle();
    expect(find.text('Genres'), findsOneWidget);
    expect(find.text('Tags'), findsOneWidget);

    await tester.tap(find.text('Adventure'));
    await tester.tap(find.text('Isekai'));
    await tester.pump();
    // Nothing is asked until the choice is confirmed.
    expect(api.discovered, isEmpty);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(
      api.discovered.single,
      DiscoverFilters(<String, List<String>>{
        'genres': <String>['genre:Adventure', 'tag:Isekai'],
      }),
    );
    expect(find.text('Trending now'), findsNothing);
    expect(find.byType(PosterCard), findsOneWidget);
    // The control now says what it holds.
    expect(find.text('Adventure, Isekai'), findsOneWidget);
  });

  testWidgets('walking away from the sheet changes nothing', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Genres & Tags'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Action'));
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();

    expect(api.discovered, isEmpty);
    expect(find.text('Trending now'), findsOneWidget);
  });

  testWidgets('a single select applies on the tap that picks it', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2024'));
    await tester.pumpAndSettle();

    expect(
      api.discovered.single,
      DiscoverFilters(<String, List<String>>{
        'year': <String>['2024'],
      }),
    );
  });

  testWidgets('pulling down reveals search, and a settled word asks discover', (tester) async {
    await pump(tester);

    await tester.fling(find.text('Browse'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    final field = find.byType(TextField);
    expect(field, findsOneWidget);
    expect(find.text('Search anime'), findsOneWidget);

    await tester.enterText(field, 'fri');
    await tester.enterText(field, 'frieren');
    await tester.pump(const Duration(milliseconds: 100));
    // Still typing: no question has been asked yet.
    expect(api.discovered, isEmpty);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(
      api.discovered.single,
      DiscoverFilters(<String, List<String>>{
        'q': <String>['frieren'],
      }),
    );
    expect(find.text('Trending now'), findsNothing);
  });

  testWidgets('switching to manga asks for its shelves and drops the anime-only controls', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Manga'));
    await tester.pumpAndSettle();

    expect(api.shelvesAsked, <String>['ANIME', 'MANGA']);
    expect(find.text('Season'), findsNothing);
    expect(find.text('Year'), findsOneWidget);
  });
}
