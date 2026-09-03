import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/json_endpoints.dart';
import '../domain/entry_update.dart';
import '../domain/track_request.dart';
import '../domain/tracked_item.dart';

part 'entries_api.g.dart';

/// The `/entries` endpoints: the reader's library and every write against it.
///
/// Object-level authorization is the server's; an entry belonging to somebody else answers
/// 404 here whatever this client asks for.
class EntriesApi {
  EntriesApi(this._dio);

  final Dio _dio;

  Future<List<TrackedItem>> list() =>
      sendJson(() => _dio.get<dynamic>('/entries'), _items);

  Future<TrackedItem> get(int entryId) =>
      sendJson(() => _dio.get<dynamic>('/entries/$entryId'), _item);

  Future<TrackedItem> track(TrackRequest request) =>
      sendJson(() => _dio.post<dynamic>('/entries', data: request.toJson()), _item);

  Future<TrackedItem> update(int entryId, EntryUpdate change) =>
      sendJson(() => _dio.patch<dynamic>('/entries/$entryId', data: change.toJson()), _item);

  Future<void> delete(int entryId) =>
      sendJson(() => _dio.delete<void>('/entries/$entryId'), (_) {});

  /// Sends the whole arrangement rather than one card's new position: a drop moves everything
  /// after it, and sending the result is what lets a retry be harmless.
  Future<List<TrackedItem>> reorderFavourites(List<int> entryIds) => sendJson(
    () => _dio.put<dynamic>(
      '/entries/favourites/order',
      data: <String, dynamic>{'entryIds': entryIds},
    ),
    _items,
  );

  TrackedItem _item(dynamic body) => oneJson(body, TrackedItem.fromJson);

  List<TrackedItem> _items(dynamic body) => manyJson(body, TrackedItem.fromJson);
}

@Riverpod(keepAlive: true)
EntriesApi entriesApi(Ref ref) => EntriesApi(ref.watch(apiClientProvider));
