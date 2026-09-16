import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/item_state.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/catalog/data/catalog_api.dart';
import 'package:nexus_library/src/features/catalog/domain/discover_filters.dart';
import 'package:nexus_library/src/features/catalog/domain/filter_field.dart';

Map<String, dynamic> _hit({Map<String, dynamic> changes = const <String, dynamic>{}}) =>
    <String, dynamic>{
      'mediaType': 'GAME',
      'source': 'IGDB',
      'externalId': '1020',
      'title': 'Grand Theft Auto V',
      'coverUrl': 'https://example.test/cover.jpg',
      'releaseDate': '2013-09-17',
      'facets': <String, dynamic>{'rating': 92.4},
      ...changes,
    };

/// The reader's own entry, as `TrackedItemResponse` sends it inside a media response.
Map<String, dynamic> _entry() => <String, dynamic>{
  'id': 31,
  'mediaType': 'GAME',
  'source': 'IGDB',
  'externalId': '1020',
  'title': 'Grand Theft Auto V',
  'status': 'COMPLETED',
  'favorite': false,
};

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

ResponseBody _json(dynamic body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: <String, List<String>>{
    Headers.contentTypeHeader: <String>[Headers.jsonContentType],
  },
);

({CatalogApi api, _Server server}) _build(
  ResponseBody Function(RequestOptions options) respond,
) {
  final server = _Server(respond);
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
    ..httpClientAdapter = server;
  return (api: CatalogApi(dio), server: server);
}

void main() {
  group('search', () {
    test('asks with the media type the server spells', () async {
      final built = _build((_) => _json(<dynamic>[_hit()]));

      final results = await built.api.search(
        mediaType: MediaType.game,
        query: 'grand theft',
      );

      final sent = built.server.seen.single;
      expect(sent.path, '/catalog/search');
      expect(sent.queryParameters, <String, dynamic>{
        'mediaType': 'GAME',
        'q': 'grand theft',
      });
      expect(results.single.title, 'Grand Theft Auto V');
      expect(results.single.facets['rating'], 92.4);
    });

    test('accepts a hit with nothing beside the title', () async {
      final built = _build(
        (_) => _json(<dynamic>[
          _hit(
            changes: <String, dynamic>{'facets': null, 'coverUrl': null, 'releaseDate': null},
          ),
        ]),
      );

      final result = (await built.api.search(mediaType: MediaType.game, query: 'x')).single;

      expect(result.facets, isEmpty);
      expect(result.coverUrl, isNull);
      expect(result.releaseDate, isNull);
    });

    test('surfaces the rate limit as what it is', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{'message': 'Too many searches.'}, status: 429),
      );

      await expectLater(
        built.api.search(mediaType: MediaType.game, query: 'x'),
        throwsA(isA<ServerFailure>().having((e) => e.isRateLimited, 'isRateLimited', isTrue)),
      );
    });
  });

  group('media detail', () {
    test('reads a title the reader is not tracking', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          ..._hit(),
          'itemState': 'RELEASED',
          'metadata': <String, dynamic>{'summary': 'A long one.'},
          'entry': null,
        }),
      );

      final detail = await built.api.media(source: Source.igdb, externalId: '1020');

      expect(built.server.seen.single.path, '/catalog/media/IGDB/1020');
      expect(detail.itemState, ItemState.released);
      expect(detail.metadata['summary'], 'A long one.');
      expect(detail.entry, isNull);
    });

    test("carries the reader's own entry when there is one", () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          ..._hit(),
          'itemState': 'RELEASED',
          'entry': _entry(),
        }),
      );

      final detail = await built.api.media(source: Source.igdb, externalId: '1020');

      expect(detail.entry?.id, 31);
      expect(detail.entry?.isFavourite, isFalse);
    });

    test('escapes an external id that would otherwise change the path', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{..._hit(), 'itemState': 'RELEASED'}),
      );

      await built.api.media(source: Source.openLibrary, externalId: 'works/OL45804W');

      expect(built.server.seen.single.path, '/catalog/media/OPEN_LIBRARY/works%2FOL45804W');
    });

    test('survives a state this build has never heard of', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{..._hit(), 'itemState': 'CANCELLED'}),
      );

      final detail = await built.api.media(source: Source.igdb, externalId: '1020');

      expect(detail.itemState, ItemState.unknown);
    });

    test('names the upstream service that is down', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'message': 'Game data is unavailable.',
          'unavailableService': 'IGDB',
        }, status: 502),
      );

      await expectLater(
        built.api.media(source: Source.igdb, externalId: '1020'),
        throwsA(
          isA<ServerFailure>().having(
            (e) => e.unavailableService,
            'unavailableService',
            'IGDB',
          ),
        ),
      );
    });
  });

  group('browse', () {
    test('reads the rows a module offers', () async {
      final built = _build(
        (_) => _json(<dynamic>[
          <String, dynamic>{
            'id': 'popular',
            'label': 'Popular now',
            'onHome': true,
            'onBrowse': true,
          },
        ]),
      );

      final shelves = await built.api.shelves(MediaType.anime);

      expect(built.server.seen.single.queryParameters, <String, dynamic>{
        'mediaType': 'ANIME',
      });
      expect(shelves.single.id, 'popular');
      expect(shelves.single.onHome, isTrue);
    });

    test('asks for one page of one shelf', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'items': <dynamic>[_hit()],
          'hasMore': true,
        }),
      );

      final page = await built.api.browse(
        mediaType: MediaType.game,
        shelf: 'popular',
        page: 3,
      );

      expect(built.server.seen.single.queryParameters, <String, dynamic>{
        'mediaType': 'GAME',
        'shelf': 'popular',
        'page': 3,
      });
      expect(page.items.single.externalId, '1020');
      expect(page.hasMore, isTrue);
    });

    test('asks for one page of what a studio made', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'name': 'WHITE FOX',
          'items': <dynamic>[_hit()],
          'hasMore': true,
        }),
      );

      final works = await built.api.studioWorks(
        source: Source.anilist,
        studioId: '314',
        page: 2,
      );

      final sent = built.server.seen.single;
      expect(sent.path, '/catalog/studios/ANILIST/314');
      expect(sent.queryParameters, <String, dynamic>{'page': 2});
      expect(works.name, 'WHITE FOX');
      expect(works.items.single.title, 'Grand Theft Auto V');
      expect(works.hasMore, isTrue);
    });

    test('reads an empty shelf without inventing a page', () async {
      final built = _build((_) => _json(<String, dynamic>{'items': <dynamic>[]}));

      final page = await built.api.browse(mediaType: MediaType.book, shelf: 'new');

      expect(page.items, isEmpty);
      expect(page.hasMore, isFalse);
    });
  });

  group('filters', () {
    test('reads the controls a media type offers', () async {
      final built = _build(
        (_) => _json(<dynamic>[
          <String, dynamic>{'id': 'q', 'label': 'Search', 'kind': 'TEXT', 'options': <dynamic>[]},
          <String, dynamic>{
            'id': 'genres',
            'label': 'Genres & Tags',
            'kind': 'MULTI',
            'options': <dynamic>[
              <String, dynamic>{'value': 'genre:Action', 'label': 'Action'},
            ],
          },
        ]),
      );

      final fields = await built.api.filters(MediaType.anime);

      final sent = built.server.seen.single;
      expect(sent.path, '/catalog/filters');
      expect(sent.queryParameters, <String, dynamic>{'mediaType': 'ANIME'});
      expect(fields.map((f) => f.kind), <FilterKind>[FilterKind.text, FilterKind.multi]);
      expect(fields.last.options.single.value, 'genre:Action');
      expect(fields.last.options.single.label, 'Action');
    });

    test('survives a control kind this build has never heard of', () async {
      final built = _build(
        (_) => _json(<dynamic>[
          <String, dynamic>{'id': 'range', 'label': 'Score', 'kind': 'RANGE', 'options': null},
        ]),
      );

      final field = (await built.api.filters(MediaType.anime)).single;

      expect(field.kind, FilterKind.unknown);
      expect(field.options, isEmpty);
    });
  });

  group('discover', () {
    test('repeats a multi-select value rather than joining it', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'items': <dynamic>[_hit()],
          'hasMore': true,
        }),
      );

      final page = await built.api.discover(
        mediaType: MediaType.anime,
        filters: DiscoverFilters(<String, List<String>>{
          'genres': <String>['genre:Slice of Life', 'tag:Isekai'],
          'year': <String>['2024'],
        }),
        page: 2,
      );

      final sent = built.server.seen.single;
      expect(sent.path, '/catalog/discover');
      final query = sent.uri.queryParametersAll;
      expect(query['genres'], <String>['genre:Slice of Life', 'tag:Isekai']);
      expect(query['year'], <String>['2024']);
      expect(query['mediaType'], <String>['ANIME']);
      expect(query['page'], <String>['2']);
      expect(page.items.single.externalId, '1020');
      expect(page.hasMore, isTrue);
    });

    test('surfaces the rate limit as what it is', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{'message': 'Too many searches.'}, status: 429),
      );

      await expectLater(
        built.api.discover(
          mediaType: MediaType.anime,
          filters: DiscoverFilters(<String, List<String>>{
            'q': <String>['frieren'],
          }),
        ),
        throwsA(isA<ServerFailure>().having((e) => e.isRateLimited, 'isRateLimited', isTrue)),
      );
    });
  });
}
