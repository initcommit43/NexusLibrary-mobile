import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/catalog/application/studio_catalogue.dart';
import 'package:nexus_library/src/features/catalog/data/catalog_api.dart';
import 'package:nexus_library/src/features/catalog/domain/search_result.dart';
import 'package:nexus_library/src/features/catalog/domain/studio_works.dart';

import 'catalog_fakes.dart';

SearchResult _work(String id) => SearchResult(
  mediaType: MediaType.anime,
  source: Source.anilist,
  externalId: id,
  title: 'Work $id',
);

void main() {
  late FakeCatalogApi api;
  late ProviderContainer container;

  setUp(() {
    api = FakeCatalogApi(
      studioPages: <int, StudioWorks>{
        1: StudioWorks(name: 'ENGI', items: <SearchResult>[_work('1')], hasMore: true),
        2: StudioWorks(name: 'ENGI', items: <SearchResult>[_work('2')]),
      },
    );
    container = ProviderContainer(overrides: [catalogApiProvider.overrideWithValue(api)]);
    addTearDown(container.dispose);
  });

  final provider = studioCatalogueProvider(Source.anilist, '1234');

  /// Held open for the length of a test: the provider disposes itself once nothing listens.
  Future<StudioListing> first() async {
    container.listen(provider, (_, _) {});
    return container.read(provider.future);
  }

  test('opens on the first page, named by the source', () async {
    final listing = await first();

    expect(listing.name, 'ENGI');
    expect(listing.works.single.externalId, '1');
    expect(listing.hasMore, isTrue);
    expect(api.studioPagesAsked, <int>[1]);
  });

  test('adds the next page under what is already shown', () async {
    await first();

    await container.read(provider.notifier).loadMore();

    final listing = container.read(provider).value!;
    expect(listing.works.map((work) => work.externalId), <String>['1', '2']);
    expect(listing.hasMore, isFalse);
    expect(api.studioPagesAsked, <int>[1, 2]);
  });

  test('asks for nothing once the source says there is no more', () async {
    await first();
    await container.read(provider.notifier).loadMore();

    await container.read(provider.notifier).loadMore();

    expect(api.studioPagesAsked, <int>[1, 2]);
  });

  test('a page that fails leaves what was loaded, ready to ask again', () async {
    await first();
    api.refuseStudio = true;

    await expectLater(container.read(provider.notifier).loadMore(), throwsA(isA<ApiFailure>()));

    final listing = container.read(provider).value!;
    expect(listing.works.single.externalId, '1');
    expect(listing.loadingMore, isFalse);
    expect(listing.hasMore, isTrue);
  });
}
