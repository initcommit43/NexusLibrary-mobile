import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';

final RequestOptions _request = RequestOptions(path: '/entries');

DioException _refused(int status, dynamic body) => DioException(
  requestOptions: _request,
  type: DioExceptionType.badResponse,
  response: Response<dynamic>(requestOptions: _request, statusCode: status, data: body),
);

DioException _unreached(DioExceptionType type) =>
    DioException(requestOptions: _request, type: type);

void main() {
  test('reports an unreachable server as a network failure', () {
    final failure = ApiFailure.from(_unreached(DioExceptionType.connectionError));

    expect(failure, isA<NetworkFailure>());
    expect(failure.message, contains('Could not reach'));
  });

  test('separates a timeout from being offline, because the advice differs', () {
    expect(
      ApiFailure.from(_unreached(DioExceptionType.receiveTimeout)).message,
      contains('took too long'),
    );
  });

  test("prefers the server's wording over anything invented here", () {
    final failure = ApiFailure.from(
      _refused(409, <String, dynamic>{'message': 'That shelf name is already yours.'}),
    );

    expect(failure.message, 'That shelf name is already yours.');
  });

  test('falls back per status when the response carries no message', () {
    final failure = ApiFailure.from(_refused(503, null));

    expect(failure, isA<ServerFailure>());
    expect(failure.message, contains('having trouble'));
  });

  test('keeps the field errors a form needs to point at what was wrong', () {
    final failure = ApiFailure.from(
      _refused(400, <String, dynamic>{
        'message': 'Check the form.',
        'fieldErrors': <String, dynamic>{'username': 'Already taken.'},
      }),
    ) as ServerFailure;

    expect(failure.fieldErrors, <String, String>{'username': 'Already taken.'});
  });

  test('carries the named upstream service so a banner need not parse prose', () {
    final failure = ApiFailure.from(
      _refused(502, <String, dynamic>{
        'message': 'Game search is unavailable.',
        'unavailableService': 'IGDB',
      }),
    ) as ServerFailure;

    expect(failure.unavailableService, 'IGDB');
  });

  test('marks 401 as the session being gone rather than the request being wrong', () {
    final failure = ApiFailure.from(_refused(401, null)) as ServerFailure;

    expect(failure.isUnauthorized, isTrue);
    expect(failure.isRateLimited, isFalse);
  });

  test('survives a gateway answering an API call with HTML', () {
    final failure = ApiFailure.from(_refused(504, '<html>Gateway Timeout</html>'));

    expect(failure, isA<ServerFailure>());
    expect(failure.message, contains('having trouble'));
  });
}
