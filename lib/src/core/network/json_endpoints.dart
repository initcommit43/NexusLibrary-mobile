import 'package:dio/dio.dart';

import 'api_failure.dart';

/// The reading half of an API class: run the call, read the body, and let nothing out of it
/// that is not an [ApiFailure].
///
/// Functions rather than a base class or a mixin: they hold no state, and an API class should
/// read as the list of endpoints it is rather than inherit a reading vocabulary into the
/// interface its callers see.
Future<T> sendJson<T>(
  Future<Response<dynamic>> Function() call,
  T Function(dynamic body) read,
) async {
  try {
    return read((await call()).data);
  } on DioException catch (error) {
    throw ApiFailure.from(error);
  }
}

T oneJson<T>(dynamic body, T Function(Map<String, dynamic> json) fromJson) {
  if (body is! Map<String, dynamic>) {
    throw const MalformedResponseFailure();
  }
  try {
    return fromJson(body);
  } on TypeError {
    // A field arriving as the wrong type means the server moved under an installed build.
    // That is an unreadable answer rather than a fault here, and must not be a crash.
    throw const MalformedResponseFailure();
  }
}

List<T> manyJson<T>(dynamic body, T Function(Map<String, dynamic> json) fromJson) {
  if (body is! List) {
    throw const MalformedResponseFailure();
  }
  return <T>[for (final row in body) oneJson(row, fromJson)];
}

/// The same, for an endpoint that answers with nothing when it has nothing to say.
///
/// An empty body is an ordinary answer there rather than a malformed one: a reader who has
/// never chosen a banner has no banner, and that is not a failure to report.
T? maybeJson<T>(dynamic body, T Function(Map<String, dynamic> json) fromJson) {
  if (body == null || (body is String && body.trim().isEmpty)) {
    return null;
  }
  return oneJson(body, fromJson);
}
