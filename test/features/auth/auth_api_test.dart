import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/auth/data/auth_api.dart';
import 'package:nexus_library/src/features/auth/domain/agreement.dart';

/// Answers requests from a script instead of a socket, so the tests exercise the real Dio
/// pipeline without a server.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.respond);

  final ResponseBody Function(RequestOptions options) respond;
  final List<RequestOptions> received = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    received.add(options);
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Map<String, dynamic> body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: <String, List<String>>{
    Headers.contentTypeHeader: <String>[Headers.jsonContentType],
  },
);

/// No body at all, which is literally what register answers with — not an empty object.
ResponseBody _accepted() => ResponseBody.fromString('', 202);

({AuthApi api, _FakeAdapter adapter}) _build(
  ResponseBody Function(RequestOptions options) respond,
) {
  final adapter = _FakeAdapter(respond);
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
    ..httpClientAdapter = adapter;
  return (api: AuthApi(dio), adapter: adapter);
}

const Map<String, dynamic> _user = <String, dynamic>{
  'id': 1,
  'email': 'reader@example.com',
  'username': 'reader',
};

void main() {
  group('login', () {
    test('identifies itself as a native client', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'accessToken': 'access',
          'refreshToken': 'refresh',
          'user': _user,
        }),
      );

      await built.api.login(login: 'reader@example.com', password: 'correct-horse');

      final sent = built.adapter.received.single.data as Map<String, dynamic>;
      expect(sent['client'], 'NATIVE');
    });

    test('sends the username or address as login, not as email', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'accessToken': 'access',
          'refreshToken': 'refresh',
          'user': _user,
        }),
      );

      await built.api.login(login: 'reader', password: 'correct-horse');

      final sent = built.adapter.received.single.data as Map<String, dynamic>;
      expect(sent['login'], 'reader');
      expect(sent.containsKey('email'), isFalse);
    });

    test('returns both tokens and the user', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'accessToken': 'access',
          'refreshToken': 'refresh',
          'user': _user,
        }),
      );

      final session = await built.api.login(
        login: 'reader@example.com',
        password: 'correct-horse',
      );

      expect(session.accessToken, 'access');
      expect(session.refreshToken, 'refresh');
      expect(session.user.username, 'reader');
    });

    test('rejects a browser session rather than carrying a null inward', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{'accessToken': 'access', 'user': _user}),
      );

      await expectLater(
        built.api.login(login: 'reader@example.com', password: 'correct-horse'),
        throwsA(
          isA<MalformedResponseFailure>().having(
            (e) => e.message,
            'message',
            contains('browser session'),
          ),
        ),
      );
    });

    test('prefers the server wording over an invented one', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{'message': 'Email or password is incorrect.'}, status: 401),
      );

      await expectLater(
        built.api.login(login: 'reader@example.com', password: 'wrong'),
        throwsA(
          isA<ServerFailure>()
              .having((e) => e.message, 'message', 'Email or password is incorrect.')
              .having((e) => e.isUnauthorized, 'isUnauthorized', isTrue),
        ),
      );
    });

    test('reports unreachability rather than a status it never got', () async {
      final built = _build(
        (options) => throw DioException.connectionError(
          requestOptions: options,
          reason: 'no route to host',
        ),
      );

      await expectLater(
        built.api.login(login: 'reader@example.com', password: 'correct-horse'),
        throwsA(
          isA<NetworkFailure>().having(
            (e) => e.message,
            'message',
            contains('Could not reach'),
          ),
        ),
      );
    });
  });

  group('register', () {
    test('sends the date of birth as a zero-padded calendar date', () async {
      final built = _build((_) => _accepted());

      await built.api.register(
        email: 'reader@example.com',
        username: 'reader',
        password: 'correct-horse-battery',
        dateOfBirth: DateTime(2000, 9, 4, 23, 30),
        acceptedAgreements: const <AcceptedAgreement>[],
      );

      final sent = built.adapter.received.single.data as Map<String, dynamic>;
      expect(sent['dateOfBirth'], '2000-09-04');
    });

    test('accepts the empty 202 that opens no session', () async {
      final built = _build((_) => _accepted());

      await expectLater(
        built.api.register(
          email: 'reader@example.com',
          username: 'reader',
          password: 'correct-horse-battery',
          dateOfBirth: DateTime(2000, 9, 4),
          acceptedAgreements: const <AcceptedAgreement>[],
        ),
        completes,
      );
    });

    test('identifies itself as native and ticks the superseded boolean', () async {
      final built = _build((_) => _accepted());

      await built.api.register(
        email: 'reader@example.com',
        username: 'reader',
        password: 'correct-horse-battery',
        dateOfBirth: DateTime(2000, 9, 4),
        acceptedAgreements: const <AcceptedAgreement>[],
      );

      final sent = built.adapter.received.single.data as Map<String, dynamic>;
      expect(sent['client'], 'NATIVE');
      expect(sent['acceptedTerms'], isTrue);
      expect(sent['acceptedAgreements'], isEmpty);
    });

    test('names the exact documents and versions it rendered', () async {
      final built = _build((_) => _accepted());

      await built.api.register(
        email: 'reader@example.com',
        username: 'reader',
        password: 'correct-horse-battery',
        dateOfBirth: DateTime(2000, 9, 4),
        acceptedAgreements: const <AcceptedAgreement>[
          AcceptedAgreement(document: Agreement.terms, version: '2026-09-14'),
          AcceptedAgreement(document: Agreement.eula, version: '2026-09-19'),
        ],
      );

      final sent = built.adapter.received.single.data as Map<String, dynamic>;
      expect(sent['acceptedAgreements'], <Map<String, dynamic>>[
        <String, dynamic>{'document': 'TERMS', 'version': '2026-09-14'},
        <String, dynamic>{'document': 'EULA', 'version': '2026-09-19'},
      ]);
    });

    test('surfaces per-field errors so a form can point at them', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'message': 'Please check the highlighted fields.',
          'fieldErrors': <String, dynamic>{'username': 'is already taken'},
        }, status: 409),
      );

      await expectLater(
        built.api.register(
          email: 'reader@example.com',
          username: 'reader',
          password: 'correct-horse-battery',
          dateOfBirth: DateTime(2000, 9, 4),
          acceptedAgreements: const <AcceptedAgreement>[],
        ),
        throwsA(
          isA<ServerFailure>().having(
            (e) => e.fieldErrors,
            'fieldErrors',
            <String, String>{'username': 'is already taken'},
          ),
        ),
      );
    });
  });

  group('refresh', () {
    test('presents the stored token and returns the rotated one', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'accessToken': 'access-2',
          'refreshToken': 'refresh-2',
          'user': _user,
        }),
      );

      final session = await built.api.refresh('refresh-1');

      final sent = built.adapter.received.single.data as Map<String, dynamic>;
      expect(sent['refreshToken'], 'refresh-1');
      expect(session.refreshToken, 'refresh-2');
    });
  });

  group('logout', () {
    test('does not fail when the network does', () async {
      final built = _build(
        (options) => throw DioException.connectionError(
          requestOptions: options,
          reason: 'offline',
        ),
      );

      await expectLater(built.api.logout('refresh'), completes);
    });
  });

  group('logoutEverywhere', () {
    test('reports failure, since a lost phone depends on it', () async {
      final built = _build(
        (options) => throw DioException.connectionError(
          requestOptions: options,
          reason: 'offline',
        ),
      );

      await expectLater(built.api.logoutEverywhere(), throwsA(isA<NetworkFailure>()));
    });
  });

  group('password reset', () {
    test('identifies itself as native, which is what excuses the bot check', () async {
      final built = _build((_) => ResponseBody.fromString('', 204));

      await built.api.forgotPassword('reader@example.com');

      final sent = built.adapter.received.single.data as Map<String, dynamic>;
      // Optional on this endpoint and absent reads as WEB, so leaving it out would ask for a
      // token this app cannot produce.
      expect(sent['client'], 'NATIVE');
      expect(sent['email'], 'reader@example.com');
    });

    test('says nothing about an address that has no account', () async {
      // The server answers 204 for a stranger's address exactly as it does for a real one.
      final built = _build((_) => ResponseBody.fromString('', 204));

      await expectLater(built.api.forgotPassword('nobody@example.com'), completes);
    });

    test('is silent when the address is over its cap, rather than failing', () async {
      final built = _build((_) => ResponseBody.fromString('', 204));

      await expectLater(built.api.forgotPassword('reader@example.com'), completes);
      expect(built.adapter.received.single.path, '/auth/forgot-password');
    });

    test('sends the mailed token and the new password', () async {
      final built = _build((_) => ResponseBody.fromString('', 204));

      await built.api.resetPassword(token: 'mailed-token', password: 'correct-horse-battery');

      final sent = built.adapter.received.single.data as Map<String, dynamic>;
      expect(built.adapter.received.single.path, '/auth/reset-password');
      expect(sent, <String, dynamic>{
        'token': 'mailed-token',
        'password': 'correct-horse-battery',
      });
    });

    test('reports a spent or unknown token', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{'message': 'That link has expired.'}, status: 400),
      );

      await expectLater(
        built.api.resetPassword(token: 'spent', password: 'correct-horse-battery'),
        throwsA(
          isA<ServerFailure>().having((f) => f.message, 'message', 'That link has expired.'),
        ),
      );
    });
  });

  group('verification', () {
    test('spends the mailed token in the body', () async {
      final built = _build((_) => ResponseBody.fromString('', 204));

      await built.api.verifyEmail('mailed-token');

      expect(built.adapter.received.single.path, '/auth/verify-email');
      expect(built.adapter.received.single.data, <String, dynamic>{'token': 'mailed-token'});
    });

    test('reports a dead link as gone', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{'message': 'That link has expired.'}, status: 410),
      );

      await expectLater(
        built.api.verifyEmail('spent'),
        throwsA(isA<ServerFailure>().having((f) => f.status, 'status', 410)),
      );
    });

    test('asks for another confirmation link by address', () async {
      final built = _build((_) => ResponseBody.fromString('', 204));

      await built.api.resendVerification('reader@example.com');

      expect(built.adapter.received.single.path, '/auth/verify-email/resend');
      expect(built.adapter.received.single.data, <String, dynamic>{
        'email': 'reader@example.com',
      });
    });
  });
}
