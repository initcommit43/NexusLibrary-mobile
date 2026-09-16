import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/source.dart';
import '../data/catalog_api.dart';
import '../domain/search_result.dart';

part 'studio_catalogue.g.dart';

/// Everything of a studio's loaded so far.
class StudioListing {
  const StudioListing({
    required this.name,
    required this.works,
    required this.hasMore,
    required this.page,
    this.loadingMore = false,
  });

  final String? name;
  final List<SearchResult> works;
  final bool hasMore;

  /// The last page fetched, so the next one asked for is the one after it.
  final int page;

  final bool loadingMore;

  StudioListing copyWith({bool? loadingMore}) => StudioListing(
    name: name,
    works: works,
    hasMore: hasMore,
    page: page,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

/// One studio's works, a page at a time.
///
/// Pages add to what is shown rather than replacing it, because a catalogue is read down; and a
/// page that fails to load leaves what is already there in place, so the reader can ask again.
@riverpod
class StudioCatalogue extends _$StudioCatalogue {
  @override
  Future<StudioListing> build(Source source, String studioId) async {
    final first = await ref
        .watch(catalogApiProvider)
        .studioWorks(source: source, studioId: studioId);
    return StudioListing(name: first.name, works: first.items, hasMore: first.hasMore, page: 1);
  }

  Future<void> loadMore() async {
    final held = state.value;
    if (held == null || !held.hasMore || held.loadingMore) return;

    state = AsyncData<StudioListing>(held.copyWith(loadingMore: true));
    try {
      final next = await ref
          .read(catalogApiProvider)
          .studioWorks(source: source, studioId: studioId, page: held.page + 1);
      state = AsyncData<StudioListing>(
        StudioListing(
          name: next.name ?? held.name,
          works: <SearchResult>[...held.works, ...next.items],
          hasMore: next.hasMore,
          page: held.page + 1,
        ),
      );
    } catch (_) {
      state = AsyncData<StudioListing>(held);
      rethrow;
    }
  }
}
