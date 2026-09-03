import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';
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

  Future<List<TrackedItem>> list() => _send(() => _dio.get<dynamic>('/entries'), _items);

  Future<TrackedItem> get(int entryId) =>
      _send(() => _dio.get<dynamic>('/entries/$entryId'), _item);

  Future<TrackedItem> track(TrackRequest request) =>
      _send(() => _dio.post<dynamic>('/entries', data: request.toJson()), _item);

  Future<TrackedItem> update(int entryId, EntryUpdate change) =>
      _send(() => _dio.patch<dynamic>('/entries/$entryId', data: change.toJson()), _item);

  Future<void> delete(int entryId) async {
    try {
      await _dio.delete<void>('/entries/$entryId');
    } on DioException catch (error) {
      throw ApiFailure.from(error);
    }
  }

  /// Sends the whole arrangement rather than one card's new position: a drop moves everything
  /// after it, and sending the result is what lets a retry be harmless.
  Future<List<TrackedItem>> reorderFavourites(List<int> entryIds) => _send(
    () => _dio.put<dynamic>(
      '/entries/favourites/order',
      data: <String, dynamic>{'entryIds': entryIds},
    ),
    _items,
  );

  Future<T> _send<T>(
    Future<Response<dynamic>> Function() call,
    T Function(dynamic body) read,
  ) async {
    try {
      return read((await call()).data);
    } on DioException catch (error) {
      throw ApiFailure.from(error);
    }
  }

  List<TrackedItem> _items(dynamic body) {
    if (body is! List) {
      throw const MalformedResponseFailure();
    }
    return <TrackedItem>[for (final row in body) _item(row)];
  }

  TrackedItem _item(dynamic body) {
    if (body is! Map<String, dynamic>) {
      throw const MalformedResponseFailure();
    }
    try {
      return TrackedItem.fromJson(body);
    } on TypeError {
      // A field arriving as the wrong type means the server moved under an installed build.
      // That is an unreadable answer rather than a fault here, and it must not be a crash.
      throw const MalformedResponseFailure();
    }
  }
}

@Riverpod(keepAlive: true)
EntriesApi entriesApi(Ref ref) => EntriesApi(ref.watch(apiClientProvider));
