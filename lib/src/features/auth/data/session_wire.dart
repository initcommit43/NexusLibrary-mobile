import '../../../core/network/api_failure.dart';
import '../domain/auth_session.dart';

/// Both halves of talking to an endpoint that opens a session, in one place.
///
/// Four endpoints issue sessions — login, register, refresh and the password change over in
/// settings — and `AuthResponse` is serialised without its null fields, so a request that
/// fails to identify itself as native gets a *valid* response with no refresh token in it
/// rather than an error. The app then works for the fifteen minutes its access token has
/// left and drops the session afterwards, with nothing to point at.
///
/// So neither half is left to a caller to remember: [nativeSessionRequest] stamps every such
/// request, and [readSession] refuses any answer that came back a browser session.
const String _nativeClient = 'NATIVE';

/// Adds `client` to a session-opening request body. `dev.nexus.auth.AuthClient.NATIVE`.
Map<String, dynamic> nativeSessionRequest(Map<String, dynamic> fields) =>
    <String, dynamic>{...fields, 'client': _nativeClient};

/// Reads a session response, or says exactly what went wrong with it.
AuthSession readSession(dynamic body) {
  if (body is! Map<String, dynamic>) {
    throw const MalformedResponseFailure('The server returned an empty response.');
  }
  if (body['refreshToken'] == null) {
    throw const MalformedResponseFailure(
      'The server opened a browser session, which this app cannot keep. '
      'The request did not identify itself as a native client.',
    );
  }
  try {
    return AuthSession.fromJson(body);
  } on TypeError {
    throw const MalformedResponseFailure();
  }
}
