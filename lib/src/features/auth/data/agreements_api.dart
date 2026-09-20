import 'package:dio/dio.dart';

import '../../../core/network/api_failure.dart';
import '../domain/agreement.dart';
import 'session_wire.dart';

/// The agreement endpoints.
///
/// Which documents apply is the server's decision, taken from `client`, so nothing here
/// filters the list: a native client is simply never told about the cookie policy.
///
/// `GET /agreements` is public — a sign-up form reads it before anyone has an account — while
/// the other two are about a reader and need their token. All three sit on the intercepted
/// client: the public one does not answer 401, so the renewal it carries never fires there.
class AgreementsApi {
  AgreementsApi(this._dio);

  final Dio _dio;

  /// Every document this platform must accept, with the versions to send back.
  Future<List<AgreementDocument>> current() => _list('/agreements');

  /// Only those the signed-in reader has not accepted at their current version — what a
  /// version bump leaves behind, and what the re-acceptance prompt is built from.
  Future<List<AgreementDocument>> outstanding() => _list('/agreements/outstanding');

  /// Records acceptance for someone already signed in. Registration does not come through
  /// here: it carries its acceptances in the register body, because there is no session yet.
  Future<void> accept(List<AcceptedAgreement> agreements) async {
    try {
      await _dio.post<void>(
        '/agreements/accept',
        data: <String, dynamic>{
          'client': nativeClient,
          'agreements': <Map<String, dynamic>>[
            for (final agreement in agreements) agreement.toJson(),
          ],
        },
      );
    } on DioException catch (error) {
      throw ApiFailure.from(error);
    }
  }

  /// The words of one document, for rendering rather than linking to.
  ///
  /// Public, and deliberately not under `/agreements/{document}`: that would collide with
  /// `/agreements/outstanding`, which is about a particular reader.
  Future<AgreementText> text(Agreement document) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/agreements/documents/${document.wire}',
      );
      final body = response.data;
      if (body == null) {
        throw const MalformedResponseFailure('The server returned an empty response.');
      }
      return AgreementText.fromJson(body);
    } on DioException catch (error) {
      throw ApiFailure.from(error);
    } on TypeError {
      throw const MalformedResponseFailure();
    }
  }

  Future<List<AgreementDocument>> _list(String path) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        path,
        queryParameters: <String, dynamic>{'client': nativeClient},
      );
      return <AgreementDocument>[
        for (final entry in response.data ?? const <dynamic>[])
          AgreementDocument.fromJson(entry as Map<String, dynamic>),
      ];
    } on DioException catch (error) {
      throw ApiFailure.from(error);
    } on TypeError {
      throw const MalformedResponseFailure();
    } on ArgumentError {
      // A document this build cannot name: `$enumDecode` refuses the value. Deliberately not
      // decoded to a fallback — see [Agreement] for why consenting blindly is worse.
      throw const MalformedResponseFailure(
        'NexusLibrary asked for a document this version of the app does not know. '
        'Update the app to carry on.',
      );
    }
  }
}
