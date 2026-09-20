import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/auth/data/agreements_api.dart';
import 'package:nexus_library/src/features/auth/domain/agreement.dart';

Map<String, dynamic> _document(String document, String version) => <String, dynamic>{
  'document': document,
  'version': version,
  'url': 'https://example.test/${document.toLowerCase()}',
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

({AgreementsApi api, _Server server}) _build(
  ResponseBody Function(RequestOptions options) respond,
) {
  final server = _Server(respond);
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
    ..httpClientAdapter = server;
  return (api: AgreementsApi(dio), server: server);
}

void main() {
  group('current', () {
    test('asks as a native client, which is what scopes the list', () async {
      final built = _build((_) => _json(<dynamic>[_document('TERMS', '2026-09-14')]));

      await built.api.current();

      expect(built.server.seen.single.path, '/agreements');
      expect(built.server.seen.single.queryParameters, <String, dynamic>{'client': 'NATIVE'});
    });

    test('reads the three documents a native client is asked for', () async {
      final built = _build(
        (_) => _json(<dynamic>[
          _document('TERMS', '2026-09-14'),
          _document('PRIVACY', '2026-09-14'),
          _document('EULA', '2026-09-19'),
        ]),
      );

      final documents = await built.api.current();

      expect(
        documents.map((d) => d.document),
        <Agreement>[Agreement.terms, Agreement.privacy, Agreement.eula],
      );
      expect(documents.last.version, '2026-09-19');
      expect(documents.last.url, 'https://example.test/eula');
    });

    test('turns a document into the acceptance that answers it', () async {
      final built = _build((_) => _json(<dynamic>[_document('EULA', '2026-09-19')]));

      final accepted = (await built.api.current()).single.accepted;

      expect(accepted.toJson(), <String, dynamic>{
        'document': 'EULA',
        'version': '2026-09-19',
      });
    });

    test('refuses a document it cannot name rather than consenting blindly', () async {
      final built = _build((_) => _json(<dynamic>[_document('DATA_PROCESSING', '1')]));

      await expectLater(built.api.current(), throwsA(isA<MalformedResponseFailure>()));
    });

    test('reads an empty list as nothing outstanding', () async {
      final built = _build((_) => _json(<dynamic>[]));

      expect(await built.api.current(), isEmpty);
    });
  });

  group('outstanding', () {
    test('reads only what a version bump left behind', () async {
      final built = _build((_) => _json(<dynamic>[_document('TERMS', '2026-10-01')]));

      final documents = await built.api.outstanding();

      expect(built.server.seen.single.path, '/agreements/outstanding');
      expect(documents.single.version, '2026-10-01');
    });
  });

  group('accept', () {
    test('sends the client and every acceptance', () async {
      final built = _build((_) => _json(null, status: 204));

      await built.api.accept(<AcceptedAgreement>[
        const AcceptedAgreement(document: Agreement.terms, version: '2026-09-14'),
        const AcceptedAgreement(document: Agreement.eula, version: '2026-09-19'),
      ]);

      final sent = built.server.seen.single.data as Map<String, dynamic>;
      expect(sent['client'], 'NATIVE');
      expect(sent['agreements'], <Map<String, dynamic>>[
        <String, dynamic>{'document': 'TERMS', 'version': '2026-09-14'},
        <String, dynamic>{'document': 'EULA', 'version': '2026-09-19'},
      ]);
    });

    test('reports a refusal rather than swallowing it', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{'message': 'That version is no longer current.'}, status: 409),
      );

      await expectLater(
        built.api.accept(<AcceptedAgreement>[
          const AcceptedAgreement(document: Agreement.terms, version: 'old'),
        ]),
        throwsA(
          isA<ServerFailure>()
              .having((f) => f.status, 'status', 409)
              .having((f) => f.message, 'message', 'That version is no longer current.'),
        ),
      );
    });
  });
}
