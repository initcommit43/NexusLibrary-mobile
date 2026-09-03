import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/domain/source.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/json_endpoints.dart';
import '../domain/browse_page.dart';
import '../domain/browse_shelf.dart';
import '../domain/media_detail.dart';
import '../domain/search_result.dart';

part 'catalog_api.g.dart';

/// The `/catalog` endpoints this app uses: searching, one title, and the browse shelves.
///
/// Achievements, studio pages, filters and discover are deliberately absent — they are not
/// in the v1 scope, and an endpoint nothing calls is a contract nobody is holding to.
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
}

@Riverpod(keepAlive: true)
CatalogApi catalogApi(Ref ref) => CatalogApi(ref.watch(apiClientProvider));
