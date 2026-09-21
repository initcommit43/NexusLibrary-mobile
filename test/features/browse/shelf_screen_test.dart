import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/poster_card.dart';
import 'package:nexus_library/src/features/browse/presentation/shelf_screen.dart';
import 'package:nexus_library/src/features/catalog/domain/achievement.dart';
import 'package:nexus_library/src/features/catalog/data/catalog_api.dart';
import 'package:nexus_library/src/features/catalog/domain/browse_page.dart';
import 'package:nexus_library/src/features/catalog/domain/browse_shelf.dart';
import 'package:nexus_library/src/features/catalog/domain/discover_filters.dart';
import 'package:nexus_library/src/features/catalog/domain/filter_field.dart';
import 'package:nexus_library/src/features/catalog/domain/media_detail.dart';
import 'package:nexus_library/src/features/catalog/domain/search_result.dart';
import 'package:nexus_library/src/features/catalog/domain/studio_works.dart';

SearchResult _hit(String title) => SearchResult(
  mediaType: MediaType.anime,
  source: Source.anilist,
  externalId: title,
  title: title,
  releaseDate: DateTime.utc(2024),
  facets: const <String, dynamic>{'episodes': 12, 'format': 'TV'},
);

/// Two pages of one shelf, recording which were asked for.
class _FakeCatalogApi implements CatalogApi {
  @override
  Future<List<Achievement>> achievements({required Source source, required String externalId}) async =>
      const <Achievement>[];
  /// The shelf runs to two pages, so there is a Load more to press and an end to reach.
  static const int pages = 2;

  final List<({String shelf, int page})> asked = <({String shelf, int page})>[];

  @override
  Future<BrowsePage> browse({
    required MediaType mediaType,
    required String shelf,
    int page = 1,
  }) async {
    asked.add((shelf: shelf, page: page));
    return BrowsePage(
      items: <SearchResult>[_hit('Title $page')],
      hasMore: page < pages,
    );
  }

  @override
  Future<List<BrowseShelf>> shelves(MediaType mediaType) => throw UnimplementedError();

  @override
  Future<List<FilterField>> filters(MediaType mediaType) => throw UnimplementedError();

  @override
  Future<BrowsePage> discover({
    required MediaType mediaType,
    required DiscoverFilters filters,
    int page = 1,
  }) => throw UnimplementedError();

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

void main() {
  late _FakeCatalogApi api;

  setUp(() => api = _FakeCatalogApi());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [catalogApiProvider.overrideWithValue(api)],
        child: MaterialApp(
          theme: NexusTheme.light(),
          home: const ShelfScreen(
            mediaType: MediaType.anime,
            shelfId: 'trending',
            label: 'Trending now',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('carries the shelf name it was opened with', (tester) async {
    await pump(tester);

    expect(find.text('Trending now'), findsOneWidget);
    expect(api.asked.single.shelf, 'trending');
  });

  testWidgets('draws the shelf as covers', (tester) async {
    await pump(tester);

    expect(find.byType(PosterCard), findsOneWidget);
    expect(find.text('Title 1'), findsOneWidget);
  });

  testWidgets('load more asks for the next page and keeps what is there', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();

    expect(api.asked.map((call) => call.page), <int>[1, 2]);
    expect(find.text('Title 1'), findsOneWidget);
    expect(find.text('Title 2'), findsOneWidget);
  });

  testWidgets('stops offering more once the last page is in', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();

    expect(find.text('Load more'), findsNothing);
  });

  testWidgets('says so when the row cannot be loaded', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [catalogApiProvider.overrideWithValue(_RefusingCatalogApi())],
        child: MaterialApp(
          theme: NexusTheme.light(),
          home: const ShelfScreen(
            mediaType: MediaType.anime,
            shelfId: 'trending',
            label: 'Trending now',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('This row could not be loaded.'), findsOneWidget);
  });
}

class _RefusingCatalogApi extends _FakeCatalogApi {
  @override
  Future<BrowsePage> browse({
    required MediaType mediaType,
    required String shelf,
    int page = 1,
  }) async => throw StateError('refused');
}
