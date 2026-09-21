import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/catalog/domain/achievement.dart';
import 'package:nexus_library/src/features/catalog/data/catalog_api.dart';
import 'package:nexus_library/src/features/catalog/domain/filter_field.dart';
import 'package:nexus_library/src/features/catalog/domain/discover_filters.dart';
import 'package:nexus_library/src/features/catalog/domain/browse_page.dart';
import 'package:nexus_library/src/features/catalog/domain/browse_shelf.dart';
import 'package:nexus_library/src/features/catalog/domain/media_detail.dart';
import 'package:nexus_library/src/features/catalog/domain/search_result.dart';
import 'package:nexus_library/src/features/catalog/domain/studio_works.dart';

/// A catalogue holding the titles and studio pages a test gives it, and recording what was
/// asked of it.
class FakeCatalogApi implements CatalogApi {
  @override
  Future<List<Achievement>> achievements({required Source source, required String externalId}) async =>
      const <Achievement>[];
  FakeCatalogApi({
    this.titles = const <String, MediaDetail>{},
    this.studioPages = const <int, StudioWorks>{},
  });

  /// Keyed by `SOURCE/externalId`.
  final Map<String, MediaDetail> titles;

  /// Keyed by page number.
  final Map<int, StudioWorks> studioPages;

  final List<int> studioPagesAsked = <int>[];

  /// Set to make the next studio page fail, the way a rate limit would.
  bool refuseStudio = false;

  @override
  Future<MediaDetail> media({required Source source, required String externalId}) async {
    final found = titles['${source.wire}/$externalId'];
    if (found == null) throw const ServerFailure('No such title.', status: 404);
    return found;
  }

  @override
  Future<StudioWorks> studioWorks({
    required Source source,
    required String studioId,
    int page = 1,
  }) async {
    studioPagesAsked.add(page);
    if (refuseStudio) throw const ServerFailure('Too many requests.', status: 429);
    return studioPages[page] ?? const StudioWorks();
  }

  @override
  Future<List<SearchResult>> search({required MediaType mediaType, required String query}) =>
      throw UnimplementedError();

  @override
  Future<List<BrowseShelf>> shelves(MediaType mediaType) => throw UnimplementedError();

  @override
  Future<BrowsePage> browse({
    required MediaType mediaType,
    required String shelf,
    int page = 1,
  }) => throw UnimplementedError();

  @override
  Future<List<FilterField>> filters(MediaType mediaType) => throw UnimplementedError();

  @override
  Future<BrowsePage> discover({
    required MediaType mediaType,
    required DiscoverFilters filters,
    int page = 1,
  }) => throw UnimplementedError();
}
