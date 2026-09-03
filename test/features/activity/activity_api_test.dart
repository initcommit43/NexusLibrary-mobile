import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/activity_type.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/features/activity/data/activity_api.dart';

/// An event about a title, as the feed sends one.
Map<String, dynamic> _watched() => <String, dynamic>{
  'id': 'own:412',
  'type': 'PROGRESS',
  'mediaType': 'ANIME',
  'title': 'Frieren',
  'coverUrl': 'https://example.test/cover.jpg',
  'source': 'ANILIST',
  'externalId': '52991',
  'payload': <String, dynamic>{'from': 11, 'to': 12},
  'createdAt': '2026-09-02T19:04:11Z',
};

/// An import happened to a run rather than to a title, so everything naming one is null.
Map<String, dynamic> _imported() => <String, dynamic>{
  'id': 'import:8',
  'type': 'IMPORTED',
  'mediaType': null,
  'title': null,
  'coverUrl': null,
  'source': null,
  'externalId': null,
  'payload': <String, dynamic>{'provider': 'ANILIST', 'added': 214},
  'createdAt': '2026-09-01T08:30:00Z',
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

({ActivityApi api, _Server server}) _build(
  ResponseBody Function(RequestOptions options) respond,
) {
  final server = _Server(respond);
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
    ..httpClientAdapter = server;
  return (api: ActivityApi(dio), server: server);
}

void main() {
  group('feed', () {
    test('reads an event about a title', () async {
      final built = _build((_) => _json(<dynamic>[_watched()]));

      final event = (await built.api.feed()).single;

      expect(built.server.seen.single.queryParameters, <String, dynamic>{'limit': 50});
      expect(event.id, 'own:412');
      expect(event.type, ActivityType.progress);
      expect(event.mediaType, MediaType.anime);
      expect(event.source, Source.anilist);
      expect(event.payload['to'], 12);
      expect(event.hasTitle, isTrue);
    });

    test('reads an import, which happened to a run and names no title', () async {
      final built = _build((_) => _json(<dynamic>[_imported()]));

      final event = (await built.api.feed()).single;

      expect(event.type, ActivityType.imported);
      expect(event.type.isRun, isTrue);
      expect(event.mediaType, isNull);
      expect(event.title, isNull);
      expect(event.hasTitle, isFalse);
      expect(event.payload['added'], 214);
    });

    test('survives an event type this build has never heard of', () async {
      final built = _build(
        (_) => _json(<dynamic>[
          <String, dynamic>{..._watched(), 'type': 'LENT_TO_A_FRIEND'},
        ]),
      );

      expect((await built.api.feed()).single.type, ActivityType.unknown);
    });

    test('asks for more only when told to', () async {
      final built = _build((_) => _json(<dynamic>[]));

      await built.api.feed(limit: 200);

      expect(built.server.seen.single.queryParameters, <String, dynamic>{'limit': 200});
    });

    test('forgets one event by its prefixed id', () async {
      final built = _build((_) => ResponseBody.fromString('', 204));

      await built.api.forget('own:412');

      final sent = built.server.seen.single;
      expect(sent.method, 'DELETE');
      expect(sent.path, '/activity/own%3A412');
    });
  });

  group('history', () {
    test('asks for the default window without naming it', () async {
      final built = _build((_) => _json(<dynamic>[]));

      await built.api.history();

      expect(built.server.seen.single.queryParameters, <String, dynamic>{'weeks': 30});
    });

    test('narrows to the media types it was given', () async {
      final built = _build(
        (_) => _json(<dynamic>[
          <String, dynamic>{'date': '2026-09-02', 'amount': 7},
        ]),
      );

      final days = await built.api.history(
        weeks: 52,
        mediaTypes: <MediaType>[MediaType.anime, MediaType.game],
      );

      expect(built.server.seen.single.queryParameters, <String, dynamic>{
        'weeks': 52,
        'mediaTypes': <String>['ANIME', 'GAME'],
      });
      expect(days.single.date, DateTime(2026, 9, 2));
      expect(days.single.amount, 7);
    });

    test('leaves the filter off entirely when there is none', () async {
      final built = _build((_) => _json(<dynamic>[]));

      await built.api.history(weeks: 12);

      expect(built.server.seen.single.queryParameters.containsKey('mediaTypes'), isFalse);
    });
  });
}
