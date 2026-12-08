import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/progress_unit.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/features/catalog/domain/achievement.dart';
import 'package:nexus_library/src/features/catalog/data/catalog_api.dart';
import 'package:nexus_library/src/features/catalog/domain/browse_page.dart';
import 'package:nexus_library/src/features/catalog/domain/browse_shelf.dart';
import 'package:nexus_library/src/features/catalog/domain/discover_filters.dart';
import 'package:nexus_library/src/features/catalog/domain/filter_field.dart';
import 'package:nexus_library/src/features/catalog/domain/media_detail.dart';
import 'package:nexus_library/src/features/catalog/domain/search_result.dart';
import 'package:nexus_library/src/features/catalog/domain/studio_works.dart';
import 'package:nexus_library/src/features/home/application/home_shelves.dart';
import 'package:nexus_library/src/features/home/data/module_store.dart';
import 'package:nexus_library/src/features/library/data/entries_api.dart';
import 'package:nexus_library/src/features/library/domain/entry_update.dart';
import 'package:nexus_library/src/features/library/domain/track_request.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';

int _epoch(Duration ahead) => DateTime.now().add(ahead).millisecondsSinceEpoch ~/ 1000;

TrackedItem _entry(
  int id, {
  required String title,
  MediaType mediaType = MediaType.anime,
  TrackingStatus status = TrackingStatus.inProgress,
  Duration? airsIn,
  int episode = 1,
  int? progressCurrent,
  int? progressMax,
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
  progressUnit: switch (mediaType) {
    MediaType.manga => ProgressUnit.chapters,
    MediaType.game => ProgressUnit.minutes,
    _ => ProgressUnit.episodes,
  },
  metadata: airsIn == null
      ? const <String, dynamic>{}
      : <String, dynamic>{
          'nextEpisode': <String, dynamic>{'episode': episode, 'airingAt': _epoch(airsIn)},
        },
);

class _FakeEntriesApi implements EntriesApi {
  _FakeEntriesApi(this.entries);

  final List<TrackedItem> entries;

  @override
  Future<List<TrackedItem>> list() async => entries;

  @override
  Future<TrackedItem> get(int entryId) async => entries.firstWhere((e) => e.id == entryId);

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

/// Mirrors what the AniList adapter nominates for home: trending and newly added, in that
/// order, with a browse-only row in between to prove it is skipped.
class _FakeCatalogApi implements CatalogApi {
  @override
  Future<List<Achievement>> achievements({required Source source, required String externalId}) async =>
      const <Achievement>[];
  final List<String> browsed = <String>[];
  final List<int> pagesAsked = <int>[];

  @override
  Future<List<BrowseShelf>> shelves(MediaType mediaType) async => const <BrowseShelf>[
    BrowseShelf(id: 'trending', label: 'Trending now', onHome: true, onBrowse: true),
    BrowseShelf(id: 'popular', label: 'All time popular', onHome: false, onBrowse: true),
    BrowseShelf(id: 'newly-added', label: 'Newly added', onHome: true, onBrowse: false),
  ];

  @override
  Future<BrowsePage> browse({
    required MediaType mediaType,
    required String shelf,
    int page = 1,
  }) async {
    browsed.add('$shelf/${mediaType.wire}');
    pagesAsked.add(page);
    return BrowsePage(
      items: <SearchResult>[
        SearchResult(
          mediaType: mediaType,
          source: Source.anilist,
          externalId: '$shelf-${mediaType.wire}',
          title: '$shelf ${mediaType.wire}',
          releaseDate: DateTime.utc(2023),
          facets: const <String, dynamic>{'episodes': 28},
        ),
      ],
    );
  }

  @override
  Future<List<SearchResult>> search({required MediaType mediaType, required String query}) =>
      throw UnimplementedError();

  @override
  Future<MediaDetail> media({required Source source, required String externalId}) =>
      throw UnimplementedError();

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
  _FakeModuleStore(this.stored);

  String? stored;

  @override
  Future<String?> read() async => stored;

  @override
  Future<void> write(String slug) async => stored = slug;
}

void main() {
  late _FakeCatalogApi catalog;
  late ProviderContainer container;

  ProviderContainer containerFor(List<TrackedItem> entries, {String module = 'anime'}) {
    catalog = _FakeCatalogApi();
    return ProviderContainer(
      overrides: [
        entriesApiProvider.overrideWithValue(_FakeEntriesApi(entries)),
        catalogApiProvider.overrideWithValue(catalog),
        moduleStoreProvider.overrideWithValue(_FakeModuleStore(module)),
      ],
    );
  }

  tearDown(() => container.dispose());

  test('leads with what is airing, soonest first', () async {
    container = containerFor(<TrackedItem>[
      // Seconds of slack either side: the stored field is whole seconds, so a duration
      // written exactly on the minute would truncate to one below it.
      _entry(1, title: 'Later', airsIn: const Duration(days: 2, minutes: 1), episode: 15),
      _entry(2, title: 'Sooner', airsIn: const Duration(minutes: 17, seconds: 30), episode: 23),
    ]);

    final shelves = await container.read(homeShelvesProvider.future);

    expect(shelves.first.label, 'Airing');
    expect(shelves.first.posters.map((p) => p.title), <String>['Sooner', 'Later']);
    expect(shelves.first.posters.first.caption, 'Ep 23 in 17 minutes');
  });

  test('airing draws only from what the reader is partway through', () async {
    container = containerFor(<TrackedItem>[
      _entry(
        1,
        title: 'Planned',
        status: TrackingStatus.planning,
        airsIn: const Duration(hours: 3),
      ),
    ]);

    final shelves = await container.read(homeShelvesProvider.future);

    expect(shelves.where((s) => s.label == 'Airing'), isEmpty);
  });

  test('a title counting down above is not repeated in the shelf below it', () async {
    container = containerFor(<TrackedItem>[
      _entry(1, title: 'Counting down', airsIn: const Duration(hours: 3), progressCurrent: 9),
      _entry(2, title: 'Just watching', progressCurrent: 18, progressMax: 28),
    ]);

    final shelves = await container.read(homeShelvesProvider.future);
    final watching = shelves.firstWhere((s) => s.label == 'Watching');

    expect(watching.posters.map((p) => p.title), <String>['Just watching']);
    expect(watching.posters.single.caption, 'Ep 18 of 28');
  });

  test('names one shelf per medium, using that medium own verb', () async {
    container = containerFor(<TrackedItem>[
      _entry(1, title: 'An anime', progressCurrent: 3),
      _entry(
        2,
        title: 'A manga',
        mediaType: MediaType.manga,
        progressCurrent: 88,
        progressMax: 141,
      ),
    ]);

    final shelves = await container.read(homeShelvesProvider.future);

    expect(shelves.map((s) => s.label).take(2), <String>['Watching', 'Reading']);
    expect(
      shelves.firstWhere((s) => s.label == 'Reading').posters.single.caption,
      'Ch 88 of 141',
    );
  });

  test('groups the catalogue rows by row rather than by medium', () async {
    container = containerFor(const <TrackedItem>[]);

    final shelves = await container.read(homeShelvesProvider.future);

    expect(shelves.map((s) => s.label), <String>[
      'Trending now Anime',
      'Trending now Manga',
      'Newly added Anime',
      'Newly added Manga',
    ]);
  });

  test('asks only for the rows the adapter nominates for home', () async {
    container = containerFor(const <TrackedItem>[]);
    await container.read(homeShelvesProvider.future);

    expect(catalog.browsed, isNot(contains('popular/ANIME')));
    expect(catalog.browsed, containsAll(<String>['trending/ANIME', 'newly-added/MANGA']));
    // The server numbers pages from one and refuses anything lower.
    expect(catalog.pagesAsked, everyElement(1));
  });

  test('leaves a row out entirely rather than showing it empty', () async {
    container = containerFor(const <TrackedItem>[]);

    final shelves = await container.read(homeShelvesProvider.future);

    expect(shelves.map((s) => s.label), isNot(contains('Airing')));
    expect(shelves.map((s) => s.label), isNot(contains('Watching')));
  });

  test('a module with one medium does not name it', () async {
    container = containerFor(<TrackedItem>[
      _entry(1, title: 'A game', mediaType: MediaType.game, progressCurrent: 5400),
    ], module: 'games');

    final shelves = await container.read(homeShelvesProvider.future);

    expect(shelves.map((s) => s.label), <String>['Playing', 'Trending now', 'Newly added']);
  });

  test('the reader own shelves carry the progress their footer steps', () async {
    container = containerFor(<TrackedItem>[
      _entry(
        1,
        title: 'Counting down',
        airsIn: const Duration(hours: 3),
        progressCurrent: 22,
        progressMax: 28,
      ),
      _entry(2, title: 'Just watching', progressCurrent: 18, progressMax: 28),
    ]);

    final shelves = await container.read(homeShelvesProvider.future);
    final airing = shelves.firstWhere((s) => s.label == 'Airing').posters.single;
    final watching = shelves.firstWhere((s) => s.label == 'Watching').posters.single;

    expect((airing.progress?.entryId, airing.progress?.figure), (1, '22/28'));
    expect((watching.progress?.entryId, watching.progress?.stepLabel), (2, 'Ep'));
  });

  test('only the lead shelf runs two rows; the catalogue rows have nothing to step', () async {
    container = containerFor(<TrackedItem>[
      _entry(1, title: 'Counting down', airsIn: const Duration(hours: 3), progressCurrent: 9),
      _entry(2, title: 'Just watching', progressCurrent: 18),
      _entry(3, title: 'A manga', mediaType: MediaType.manga, progressCurrent: 88),
    ]);

    final shelves = await container.read(homeShelvesProvider.future);

    expect(shelves.where((s) => s.twoRows).map((s) => s.label), <String>['Airing']);
    expect(shelves.take(3).map((s) => s.label), <String>['Airing', 'Watching', 'Reading']);
    final catalogue = shelves.where((s) => s.mediaType != null);
    expect(catalogue, hasLength(4));
    expect(catalogue.every((s) => !s.hasFooters), isTrue);
    expect(catalogue.first.posters.single.source, Source.anilist);
  });

  test('only the catalogue rows know which shelf See all would open', () async {
    container = containerFor(<TrackedItem>[
      _entry(1, title: 'Just watching', progressCurrent: 18),
    ]);

    final shelves = await container.read(homeShelvesProvider.future);

    // The reader's own shelves are their library, which the tab already reaches.
    expect(shelves.first.label, 'Watching');
    expect(shelves.first.mediaType, isNull);
    expect(shelves.skip(1).every((s) => s.mediaType != null), isTrue);
  });

  test('a page with nothing of the reader own leads with no deep row', () async {
    container = containerFor(<TrackedItem>[]);

    final shelves = await container.read(homeShelvesProvider.future);

    expect(shelves, isNotEmpty);
    expect(shelves.any((s) => s.twoRows), isFalse);
  });

  test('airing and watching covers carry no badge; the other shelves keep theirs', () async {
    container = containerFor(<TrackedItem>[
      _entry(1, title: 'Counting down', airsIn: const Duration(hours: 3), progressCurrent: 9),
      _entry(2, title: 'Just watching', progressCurrent: 18),
      _entry(3, title: 'A manga', mediaType: MediaType.manga, progressCurrent: 88),
    ]);

    final shelves = await container.read(homeShelvesProvider.future);
    bool badged(String label) =>
        shelves.firstWhere((s) => s.label == label).posters.single.showsStatus;

    expect(badged('Airing'), isFalse);
    expect(badged('Watching'), isFalse);
    expect(badged('Reading'), isTrue);
    expect(badged('Trending now Anime'), isTrue);
  });

  test('a game footer counts its playtime in hours, with no step', () async {
    container = containerFor(<TrackedItem>[
      _entry(1, title: 'A game', mediaType: MediaType.game, progressCurrent: 11460),
    ], module: 'games');

    final shelves = await container.read(homeShelvesProvider.future);
    final progress = shelves.firstWhere((s) => s.label == 'Playing').posters.single.progress;

    expect(progress?.figure, '191 h');
    expect(progress?.stepLabel, isNull);
  });
}
