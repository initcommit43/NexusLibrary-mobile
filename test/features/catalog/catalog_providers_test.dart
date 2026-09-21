import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/features/catalog/domain/achievement.dart';
import 'package:nexus_library/src/features/catalog/application/catalog_providers.dart';
import 'package:nexus_library/src/features/catalog/data/catalog_api.dart';
import 'package:nexus_library/src/features/catalog/domain/browse_page.dart';
import 'package:nexus_library/src/features/catalog/domain/browse_shelf.dart';
import 'package:nexus_library/src/features/catalog/domain/discover_filters.dart';
import 'package:nexus_library/src/features/catalog/domain/filter_field.dart';
import 'package:nexus_library/src/features/catalog/domain/media_detail.dart';
import 'package:nexus_library/src/features/catalog/domain/search_result.dart';
import 'package:nexus_library/src/features/catalog/domain/studio_works.dart';

class _FakeCatalogApi implements CatalogApi {
  @override
  Future<List<Achievement>> achievements({required Source source, required String externalId}) async =>
      const <Achievement>[];
  final List<String> searched = <String>[];
  final List<String> discovered = <String>[];
  int filterReads = 0;

  @override
  Future<List<SearchResult>> search({
    required MediaType mediaType,
    required String query,
  }) async {
    searched.add(query);
    return <SearchResult>[
      const SearchResult(
        mediaType: MediaType.game,
        source: Source.igdb,
        externalId: '1020',
        title: 'Grand Theft Auto V',
      ),
    ];
  }

  @override
  Future<MediaDetail> media({required Source source, required String externalId}) async =>
      const MediaDetail(
        mediaType: MediaType.game,
        source: Source.igdb,
        externalId: '1020',
        title: 'Grand Theft Auto V',
      );

  @override
  Future<List<BrowseShelf>> shelves(MediaType mediaType) async => const <BrowseShelf>[
    BrowseShelf(id: 'popular', label: 'Popular now', onHome: true, onBrowse: true),
  ];

  @override
  Future<BrowsePage> browse({
    required MediaType mediaType,
    required String shelf,
    int page = 1,
  }) async => const BrowsePage();

  @override
  Future<List<FilterField>> filters(MediaType mediaType) async {
    filterReads++;
    return const <FilterField>[FilterField(id: 'q', label: 'Search', kind: FilterKind.text)];
  }

  @override
  Future<BrowsePage> discover({
    required MediaType mediaType,
    required DiscoverFilters filters,
    int page = 1,
  }) async {
    discovered.add('${filters.values}/$page');
    return const BrowsePage(hasMore: true);
  }

  @override
  Future<StudioWorks> studioWorks({
    required Source source,
    required String studioId,
    int page = 1,
  }) => throw UnimplementedError();
}

void main() {
  late _FakeCatalogApi api;
  late ProviderContainer container;

  setUp(() {
    api = _FakeCatalogApi();
    container = ProviderContainer(
      overrides: [catalogApiProvider.overrideWithValue(api)],
    );
    addTearDown(container.dispose);
  });

  test('answers an empty search box without spending a request', () async {
    final results = await container.read(mediaSearchProvider(MediaType.game, '   ').future);

    expect(results, isEmpty);
    expect(api.searched, isEmpty);
  });

  test('searches on the trimmed query, so a stray space is not a new question', () async {
    await container.read(mediaSearchProvider(MediaType.game, ' grand theft ').future);

    expect(api.searched, <String>['grand theft']);
  });

  test('reads one title', () async {
    final detail = await container.read(mediaDetailProvider(Source.igdb, '1020').future);

    expect(detail.title, 'Grand Theft Auto V');
  });

  test('reads the shelves a module offers', () async {
    final shelves = await container.read(browseShelvesProvider(MediaType.game).future);

    expect(shelves.single.label, 'Popular now');
  });

  test('holds the filter bar for the session rather than asking on every visit', () async {
    final subscription = container.listen(browseFiltersProvider(MediaType.anime), (_, _) {});
    await container.read(browseFiltersProvider(MediaType.anime).future);
    subscription.close();
    await container.pump();

    await container.read(browseFiltersProvider(MediaType.anime).future);

    expect(api.filterReads, 1);
  });

  test('treats the same choices as the same discover page', () async {
    final first = DiscoverFilters(<String, List<String>>{
      'genres': <String>['genre:Action'],
      'year': <String>['2024'],
    });
    final same = DiscoverFilters(<String, List<String>>{
      'year': <String>['2024'],
      'genres': <String>['genre:Action'],
      'season': <String>[],
    });

    final subscription = container.listen(
      discoverPageProvider(MediaType.anime, first, 1),
      (_, _) {},
    );
    await container.read(discoverPageProvider(MediaType.anime, first, 1).future);
    await container.read(discoverPageProvider(MediaType.anime, same, 1).future);
    subscription.close();

    expect(api.discovered, hasLength(1));
  });
}
