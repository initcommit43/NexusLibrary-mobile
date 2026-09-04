import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/network/cache_interceptor.dart';

/// What the backend sends on `/catalog/browse`, and nowhere else.
const String _browseCacheControl = 'private, max-age=600';

class _Server implements HttpClientAdapter {
  _Server(this._respond);

  final ResponseBody Function(RequestOptions options) _respond;

  final List<RequestOptions> seen = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(options);
    return _respond(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(dynamic body, {int status = 200, String? cacheControl}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        if (cacheControl != null) 'cache-control': <String>[cacheControl],
      },
    );

void main() {
  late DateTime now;
  late _Server server;
  late CacheInterceptor cache;
  late Dio dio;

  /// Answers with the number of calls that have reached the server, so a response served
  /// from the cache can be told apart from a fresh one by its body alone.
  ({_Server server, Dio dio, CacheInterceptor cache}) build({
    String? cacheControl = _browseCacheControl,
    int status = 200,
    int capacity = 64,
  }) {
    server = _Server(
      (options) => _json(
        <String, dynamic>{'calls': server.seen.length},
        status: status,
        cacheControl: cacheControl,
      ),
    );
    cache = CacheInterceptor(capacity: capacity, clock: () => now);
    dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
      ..httpClientAdapter = server
      ..interceptors.add(cache);
    return (server: server, dio: dio, cache: cache);
  }

  Future<Response<dynamic>> browse({String shelf = 'popular'}) => dio.get<dynamic>(
    '/catalog/browse',
    queryParameters: <String, dynamic>{'mediaType': 'GAME', 'shelf': shelf},
  );

  setUp(() {
    now = DateTime.utc(2026, 9, 4, 12);
    build();
  });

  test('serves a second identical GET without asking again', () async {
    await browse();

    final second = await browse();

    expect(server.seen, hasLength(1));
    expect(second.data, <String, dynamic>{'calls': 1});
  });

  test('the served response carries the options of the request it answers', () async {
    await browse();

    final second = await browse();

    expect(second.requestOptions.uri.queryParameters['shelf'], 'popular');
    expect(second.statusCode, 200);
  });

  test('asks again once the lifetime the server gave has passed', () async {
    await browse();

    now = now.add(const Duration(minutes: 10, seconds: 1));

    expect((await browse()).data, <String, dynamic>{'calls': 2});
    expect(server.seen, hasLength(2));
  });

  test('still serves a response one second before it expires', () async {
    await browse();

    now = now.add(const Duration(minutes: 9, seconds: 59));

    await browse();

    expect(server.seen, hasLength(1));
  });

  test('holds nothing the server did not mark cacheable', () async {
    build(cacheControl: null);

    await browse();
    await browse();

    expect(server.seen, hasLength(2));
  });

  test('holds nothing under no-store, which is what every other route sends', () async {
    build(cacheControl: 'no-store');

    await browse();
    await browse();

    expect(server.seen, hasLength(2));
  });

  test('holds nothing under no-cache, even alongside a lifetime', () async {
    build(cacheControl: 'private, no-cache, max-age=600');

    await browse();
    await browse();

    expect(server.seen, hasLength(2));
  });

  test('holds nothing for max-age=0', () async {
    build(cacheControl: 'private, max-age=0');

    await browse();
    await browse();

    expect(server.seen, hasLength(2));
  });

  test('holds nothing when the answer was not a 200', () async {
    build(status: 503);

    await expectLater(browse(), throwsA(isA<DioException>()));
    await expectLater(browse(), throwsA(isA<DioException>()));

    expect(server.seen, hasLength(2));
  });

  test('a different query is a different answer', () async {
    await browse(shelf: 'popular');

    await browse(shelf: 'upcoming');

    expect(server.seen, hasLength(2));
  });

  test('a POST is neither held nor served', () async {
    await dio.post<dynamic>('/entries');
    await dio.post<dynamic>('/entries');

    expect(server.seen, hasLength(2));
  });

  test('drops a held answer once the route stops saying it may be kept', () async {
    await browse();
    now = now.add(const Duration(minutes: 11));
    // The deployment stopped marking this cacheable between the two calls.
    server = _Server((options) => _json(<String, dynamic>{'calls': 1}));
    dio.httpClientAdapter = server;

    await browse();
    await browse();

    expect(server.seen, hasLength(2));
  });

  test('clear leaves nothing to serve the next reader', () async {
    await browse();

    cache.clear();

    await browse();
    expect(server.seen, hasLength(2));
  });

  test('drops the least recently used answer once it is full', () async {
    build(capacity: 2);
    await browse(shelf: 'a');
    await browse(shelf: 'b');
    // Serving `a` makes `b` the older of the two, so `c` should be what pushes `b` out.
    await browse(shelf: 'a');

    await browse(shelf: 'c');

    await browse(shelf: 'a');
    expect(server.seen, hasLength(3), reason: 'a should still be held');
    await browse(shelf: 'b');
    expect(server.seen, hasLength(4), reason: 'b should have been dropped');
  });
}
