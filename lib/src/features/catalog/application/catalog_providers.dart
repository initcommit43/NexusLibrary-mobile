import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/domain/source.dart';
import '../data/catalog_api.dart';
import '../domain/achievement.dart';
import '../domain/browse_page.dart';
import '../domain/browse_shelf.dart';
import '../domain/discover_filters.dart';
import '../domain/filter_field.dart';
import '../domain/media_detail.dart';
import '../domain/search_result.dart';

part 'catalog_providers.g.dart';

/// Search hits for one query. Autodisposing: a search is a question asked once, and holding
/// every one a reader ever typed would be a memory leak with a spelling.
@riverpod
Future<List<SearchResult>> mediaSearch(Ref ref, MediaType mediaType, String query) {
  final asked = query.trim();
  if (asked.isEmpty) {
    // The server rejects a blank query, and rightly. Answering it here keeps an empty search
    // box from spending the reader's rate limit on a certain 400.
    return Future<List<SearchResult>>.value(const <SearchResult>[]);
  }
  return ref.watch(catalogApiProvider).search(mediaType: mediaType, query: asked);
}

/// One title, tracked or not.
@riverpod
Future<MediaDetail> mediaDetail(Ref ref, Source source, String externalId) =>
    ref.watch(catalogApiProvider).media(source: source, externalId: externalId);

/// A game's achievements, fetched only where the shared item is not already carrying them.
///
/// Autodisposing, and quiet when it fails: no achievements is the ordinary answer for plenty
/// of games, and an error about one is worse than the silence.
@riverpod
Future<List<Achievement>> mediaAchievements(Ref ref, Source source, String externalId) async {
  try {
    return await ref.watch(catalogApiProvider).achievements(source: source, externalId: externalId);
  } on Object {
    return const <Achievement>[];
  }
}

/// The rows a media type offers. Kept alive: it is the same answer for everybody and changes
/// only when an adapter does, so paying for it once per launch is enough.
@Riverpod(keepAlive: true)
Future<List<BrowseShelf>> browseShelves(Ref ref, MediaType mediaType) =>
    ref.watch(catalogApiProvider).shelves(mediaType);

/// One page of one shelf.
@riverpod
Future<BrowsePage> browsePage(Ref ref, MediaType mediaType, String shelf, int page) =>
    ref.watch(catalogApiProvider).browse(mediaType: mediaType, shelf: shelf, page: page);

/// The controls a media type's browse page offers. Kept alive for the reason the shelves are:
/// the option lists are the same for everybody and do not change within a session.
@Riverpod(keepAlive: true)
Future<List<FilterField>> browseFilters(Ref ref, MediaType mediaType) =>
    ref.watch(catalogApiProvider).filters(mediaType);

/// One page of a narrowed browse grid. Autodisposing, like a search: a combination of filters
/// is one reader's passing question rather than a shared answer worth holding.
@riverpod
Future<BrowsePage> discoverPage(
  Ref ref,
  MediaType mediaType,
  DiscoverFilters filters,
  int page,
) => ref.watch(catalogApiProvider).discover(mediaType: mediaType, filters: filters, page: page);
