import 'package:dio/dio.dart';

/// Why a request did not succeed, worded for the person looking at the screen.
///
/// The server writes its own messages for a reader — `dev.nexus.core.web.ApiError` — so its
/// wording is preferred over anything invented here; the fallbacks cover the responses that
/// carry none. Sealed so that a caller handling failures has to account for the case where
/// nothing was reached at all, which is the one people actually hit.
sealed class ApiFailure implements Exception {
  const ApiFailure(this.message);

  factory ApiFailure.from(DioException error) {
    final response = error.response;
    if (response == null) {
      return NetworkFailure(_unreachableMessage(error.type));
    }

    final body = response.data;
    final status = response.statusCode ?? 0;
    return ServerFailure(
      _messageIn(body) ?? _fallbackFor(status),
      status: status,
      fieldErrors: _fieldErrorsIn(body),
      unavailableService: _stringAt(body, 'unavailableService'),
    );
  }

  final String message;

  @override
  String toString() => message;
}

/// The server was never reached: no connection, a name that would not resolve, a timeout, or
/// a certificate that could not be trusted. Retrying is reasonable.
final class NetworkFailure extends ApiFailure {
  const NetworkFailure(super.message);
}

/// The server answered and refused.
final class ServerFailure extends ApiFailure {
  const ServerFailure(
    super.message, {
    required this.status,
    this.fieldErrors = const <String, String>{},
    this.unavailableService,
  });

  final int status;

  /// Per-field messages from `ApiError.fieldErrors`, keyed by field name, so a form can point
  /// at what was wrong instead of showing one line above everything.
  final Map<String, String> fieldErrors;

  /// Set when the failure is an upstream provider being down rather than anything the person
  /// did, naming that provider in their terms. Structured deliberately, so a banner does not
  /// have to read prose out of [message].
  final String? unavailableService;

  /// The session is gone rather than the request being wrong: sign out rather than retry.
  bool get isUnauthorized => status == 401;

  bool get isRateLimited => status == 429;
}

/// The server answered with a body this client cannot read. Distinct from [ServerFailure]
/// because there is nothing here worth showing a person and nothing worth retrying.
final class MalformedResponseFailure extends ApiFailure {
  const MalformedResponseFailure([
    super.message = 'NexusLibrary sent something this app could not read.',
  ]);
}

String _unreachableMessage(DioExceptionType type) => switch (type) {
  DioExceptionType.connectionTimeout ||
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout =>
    'NexusLibrary took too long to answer. Check your connection and try again.',
  DioExceptionType.badCertificate =>
    'That connection could not be trusted, so the request was stopped.',
  _ => 'Could not reach NexusLibrary. Check your connection and try again.',
};

String _fallbackFor(int status) => switch (status) {
  400 || 422 => 'That was not accepted. Check what you entered and try again.',
  401 => 'Your session has expired. Please sign in again.',
  403 => 'That is not allowed on this account.',
  404 => 'That is no longer there.',
  409 => 'That conflicts with something already saved.',
  429 => 'Too many requests. Wait a minute and try again.',
  >= 500 => 'NexusLibrary is having trouble. Please try again shortly.',
  _ => 'Something went wrong. Please try again.',
};

/// Bodies are read defensively: a proxy or a gateway can answer an API call with HTML, and
/// that must not become a crash on top of whatever already went wrong.
String? _messageIn(dynamic body) {
  final message = _stringAt(body, 'message');
  return (message == null || message.isEmpty) ? null : message;
}

String? _stringAt(dynamic body, String key) {
  if (body is Map && body[key] is String) {
    return body[key] as String;
  }
  return null;
}

Map<String, String> _fieldErrorsIn(dynamic body) {
  if (body is Map && body['fieldErrors'] is Map) {
    return (body['fieldErrors'] as Map).map(
      (key, value) => MapEntry(key.toString(), value.toString()),
    );
  }
  return const <String, String>{};
}
