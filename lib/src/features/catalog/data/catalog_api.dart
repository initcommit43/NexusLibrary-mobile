import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/domain/source.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/json_endpoints.dart';
import '../domain/achievement.dart';
import '../domain/browse_page.dart';
import '../domain/browse_shelf.dart';
import '../domain/discover_filters.dart';
import '../domain/filter_field.dart';
import '../domain/media_detail.dart';
import '../domain/search_result.dart';
import '../domain/studio_works.dart';

part 'catalog_api.g.dart';

/// The `/catalog` endpoints this app uses: searching, one title, a studio's works, its
/// achievements, the browse shelves, and the filters and discover grid behind them.
class CatalogApi {
  CatalogApi(this._dio);

  final Dio _dio;

  /// Rate limited per reader rather than per address: the endpoint is authenticated, and the
  /// budget being protected is the external catalogue's. A refusal arrives as a 429.
  Future<List<SearchResult>> search({
    required MediaType mediaType,
    required String query,
  }) => sendJson(
    () => _dio.get<dynamic>(
      '/catalog/search',
      queryParameters: <String, dynamic>{'mediaType': mediaType.wire, 'q': query},
    ),
    (body) => manyJson(body, SearchResult.fromJson),
  );

  Future<MediaDetail> media({required Source source, required String externalId}) => sendJson(
    () => _dio.get<dynamic>(
      '/catalog/media/${source.wire}/${Uri.encodeComponent(externalId)}',
    ),
    (body) => oneJson(body, MediaDetail.fromJson),
  );

  /// A game's achievements, tracked or not.
  ///
  /// Asked for on its own rather than with the page: the request behind it goes out to Steam,
  /// and the rest of the title should not wait on it. A game nobody here has imported has
  /// none, which is an empty list rather than an error.
  Future<List<Achievement>> achievements({
    required Source source,
    required String externalId,
  }) => sendJson(
    () => _dio.get<dynamic>(
      '/catalog/media/${source.wire}/${Uri.encodeComponent(externalId)}/achievements',
    ),
    (body) => achievementsFrom(body),
  );

  /// Which rows this media type has, so a screen renders what exists rather than a list held
  /// here that would drift from the adapter.
  Future<List<BrowseShelf>> shelves(MediaType mediaType) => sendJson(
    () => _dio.get<dynamic>(
      '/catalog/shelves',
      queryParameters: <String, dynamic>{'mediaType': mediaType.wire},
    ),
    (body) => manyJson(body, BrowseShelf.fromJson),
  );

  Future<BrowsePage> browse({
    required MediaType mediaType,
    required String shelf,
    int page = 1,
  }) => sendJson(
    () => _dio.get<dynamic>(
      '/catalog/browse',
      queryParameters: <String, dynamic>{
        'mediaType': mediaType.wire,
        'shelf': shelf,
        'page': page,
      },
    ),
    (body) => oneJson(body, BrowsePage.fromJson),
  );

  /// The controls this media type's browse page offers, so the page draws what exists.
  Future<List<FilterField>> filters(MediaType mediaType) => sendJson(
    () => _dio.get<dynamic>(
      '/catalog/filters',
      queryParameters: <String, dynamic>{'mediaType': mediaType.wire},
    ),
    (body) => manyJson(body, FilterField.fromJson),
  );

  /// One page of a narrowed browse grid. Rate limited like search: every combination is a
  /// question only this reader asked, and answering it costs a request to the source.
  Future<BrowsePage> discover({
    required MediaType mediaType,
    required DiscoverFilters filters,
    int page = 1,
  }) => sendJson(
    () => _dio.get<dynamic>(
      '/catalog/discover',
      queryParameters: <String, dynamic>{
        ...filters.values,
        'mediaType': mediaType.wire,
        'page': page,
      },
      // Repeated rather than joined: a multi-select is several values of one name, and a
      // genre is free to contain whatever separator would have to be picked.
      options: Options(listFormat: ListFormat.multi),
    ),
    (body) => oneJson(body, BrowsePage.fromJson),
  );

  /// One page of what a studio made, newest first. Rate limited per reader like search: every
  /// page costs the external catalogue a request.
  Future<StudioWorks> studioWorks({
    required Source source,
    required String studioId,
    int page = 1,
  }) => sendJson(
    () => _dio.get<dynamic>(
      '/catalog/studios/${source.wire}/${Uri.encodeComponent(studioId)}',
      queryParameters: <String, dynamic>{'page': page},
    ),
    (body) => oneJson(body, StudioWorks.fromJson),
  );
}

@Riverpod(keepAlive: true)
CatalogApi catalogApi(Ref ref) => CatalogApi(ref.watch(apiClientProvider));
