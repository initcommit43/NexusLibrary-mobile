import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/progress_unit.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/library/data/entries_api.dart';
import 'package:nexus_library/src/features/library/domain/entry_update.dart';
import 'package:nexus_library/src/features/library/domain/track_request.dart';

/// A full row as `TrackedItemResponse` sends one, so a test can drop or bend one field
/// without restating the other twenty.
Map<String, dynamic> _row({Map<String, dynamic> changes = const <String, dynamic>{}}) =>
    <String, dynamic>{
      'id': 7,
      'mediaType': 'ANIME',
      'source': 'ANILIST',
      'externalId': '21',
      'title': 'One Piece',
      'coverUrl': 'https://example.test/cover.jpg',
      'releaseDate': '1999-10-20',
      'metadata': <String, dynamic>{'nextEpisode': 1122},
      'status': 'IN_PROGRESS',
      'rating': 92,
      'progressCurrent': 1100,
      'progressMax': null,
      'progressUnit': 'EPISODES',
      'progressExtra': <String, dynamic>{},
      'startedAt': '2019-01-05',
      'finishedAt': null,
      'favorite': true,
      'favoriteRank': 2,
      'importedFrom': 'ANILIST',
      'notes': 'Skip 54-61.',
      'updatedAt': '2026-09-01T08:30:00Z',
      'lastActivityAt': '2026-09-02T19:04:11Z',
      ...changes,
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

({EntriesApi api, _Server server}) _build(
  ResponseBody Function(RequestOptions options) respond,
) {
  final server = _Server(respond);
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
    ..httpClientAdapter = server;
  return (api: EntriesApi(dio), server: server);
}

void main() {
  group('reading', () {
    test('parses a row as the server sends it', () async {
      final built = _build((_) => _json(<dynamic>[_row()]));

      final entries = await built.api.list();

      expect(entries, hasLength(1));
      final entry = entries.single;
      expect(entry.id, 7);
      expect(entry.mediaType, MediaType.anime);
      expect(entry.source, Source.anilist);
      expect(entry.status, TrackingStatus.inProgress);
      expect(entry.progressUnit, ProgressUnit.episodes);
      expect(entry.releaseDate, DateTime(1999, 10, 20));
      expect(entry.metadata['nextEpisode'], 1122);
      expect(entry.lastActivityAt?.isUtc, isTrue);
    });

    test("reads the wire's American spelling into the app's own", () async {
      final built = _build((_) => _json(<dynamic>[_row()]));

      final entry = (await built.api.list()).single;

      expect(entry.isFavourite, isTrue);
      expect(entry.favouriteRank, 2);
    });

    test('survives a media type this build has never heard of', () async {
      final built = _build(
        (_) => _json(<dynamic>[
          _row(changes: <String, dynamic>{'mediaType': 'PODCAST'}),
        ]),
      );

      expect((await built.api.list()).single.mediaType, MediaType.unknown);
    });

    test('defaults the untyped maps rather than carrying nulls inward', () async {
      final built = _build(
        (_) => _json(<dynamic>[
          _row(changes: <String, dynamic>{'metadata': null, 'progressExtra': null}),
        ]),
      );

      final entry = (await built.api.list()).single;

      expect(entry.metadata, isEmpty);
      expect(entry.progressExtra, isEmpty);
    });

    test('reads one entry on its own', () async {
      final built = _build((_) => _json(_row()));

      final entry = await built.api.get(7);

      expect(built.server.seen.single.path, '/entries/7');
      expect(entry.title, 'One Piece');
    });
  });

  group('writing', () {
    test('sends only the fields an edit actually set', () async {
      final built = _build((_) => _json(_row()));

      await built.api.update(
        7,
        const EntryUpdate(status: TrackingStatus.completed, rating: 100),
      );

      final sent = built.server.seen.single;
      expect(sent.method, 'PATCH');
      expect(sent.path, '/entries/7');
      expect(sent.data, <String, dynamic>{'status': 'COMPLETED', 'rating': 100});
    });

    test('sends a date the way the server parses one', () async {
      final built = _build((_) => _json(_row()));

      await built.api.update(7, EntryUpdate(finishedAt: DateTime(2026, 9, 3)));

      expect(built.server.seen.single.data, <String, dynamic>{'finishedAt': '2026-09-03'});
    });

    test('starts tracking with the wire spelling of favourite', () async {
      final built = _build((_) => _json(_row(), status: 201));

      await built.api.track(
        const TrackRequest(
          source: Source.igdb,
          externalId: '1020',
          status: TrackingStatus.planning,
          isFavourite: true,
        ),
      );

      final sent = built.server.seen.single;
      expect(sent.method, 'POST');
      expect(sent.data, <String, dynamic>{
        'source': 'IGDB',
        'externalId': '1020',
        'status': 'PLANNING',
        'favorite': true,
      });
    });

    test('sends the whole favourite order, so a replay is harmless', () async {
      final built = _build((_) => _json(<dynamic>[_row()]));

      await built.api.reorderFavourites(<int>[9, 7, 3]);

      final sent = built.server.seen.single;
      expect(sent.method, 'PUT');
      expect(sent.path, '/entries/favourites/order');
      expect(sent.data, <String, dynamic>{
        'entryIds': <int>[9, 7, 3],
      });
    });

    test('deletes without expecting a body back', () async {
      final built = _build((_) => ResponseBody.fromString('', 204));

      await built.api.delete(7);

      expect(built.server.seen.single.method, 'DELETE');
    });
  });

  group('failures', () {
    test('turns a refusal into a server failure carrying the status', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{'message': 'No such entry.'}, status: 404),
      );

      await expectLater(
        built.api.get(7),
        throwsA(
          isA<ServerFailure>()
              .having((e) => e.status, 'status', 404)
              .having((e) => e.message, 'message', 'No such entry.'),
        ),
      );
    });

    test('reports being unable to reach the server as such', () async {
      final built = _build(
        (options) =>
            throw DioException.connectionError(requestOptions: options, reason: 'offline'),
      );

      await expectLater(built.api.list(), throwsA(isA<NetworkFailure>()));
    });

    test('refuses a body of the wrong shape rather than crashing', () async {
      final built = _build((_) => _json(<String, dynamic>{'not': 'a list'}));

      await expectLater(built.api.list(), throwsA(isA<MalformedResponseFailure>()));
    });

    test('refuses a field of the wrong type rather than crashing', () async {
      final built = _build(
        (_) => _json(<dynamic>[
          _row(changes: <String, dynamic>{'title': 42}),
        ]),
      );

      await expectLater(built.api.list(), throwsA(isA<MalformedResponseFailure>()));
    });
  });
}
