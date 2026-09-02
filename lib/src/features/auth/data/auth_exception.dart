/// An authentication failure worded for the person looking at the screen.
///
/// The server writes its own messages for a reader, so its wording is preferred over anything
/// invented here; the fallbacks exist for the responses that carry none.
class AuthException implements Exception {
  const AuthException(
    this.message, {
    this.fieldErrors = const <String, String>{},
    this.isSessionExpired = false,
  });

  final String message;

  /// Per-field messages from `ApiError.fieldErrors`, keyed by field name. Populated on a
  /// rejected registration, where the form can point at the field that was wrong.
  final Map<String, String> fieldErrors;

  /// The session is gone rather than the request being wrong, so the caller should sign out
  /// rather than ask the person to try again.
  final bool isSessionExpired;

  @override
  String toString() => message;
}
