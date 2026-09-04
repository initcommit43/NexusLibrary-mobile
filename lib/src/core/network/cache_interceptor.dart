import 'package:dio/dio.dart';

/// Reuses a response for as long as the server said it may be.
///
/// Dio keeps no cache of its own, so without this every visit to a shelf is a fresh round
/// trip to be told the same list. Only `/catalog/browse` says it may be kept — everything
/// else the API answers is one reader's own and carries `no-store` — but this reads the
/// header rather than the path, so nothing here has to be revisited when the backend marks
/// something else cacheable, and a route that stops saying so stops being held.
///
/// In memory only, and dropped when the session is. Ten minutes of shelf listings is not
/// worth a file on a phone that can be lost, and a device that changes hands must not serve
/// the previous reader's bodies.
///
/// A held body is handed to every caller that asks for it. Nothing mutates one — the API
/// classes read straight into immutable domain objects — and copying every list on the way
/// out would spend more than the round trip this saves.
class CacheInterceptor extends Interceptor {
  CacheInterceptor({int capacity = 64, DateTime Function()? clock})
      : _capacity = capacity,
        _now = clock ?? DateTime.now;

  static const String _cacheControlHeader = 'cache-control';

  /// A shelf is a page of about twenty titles, and browse is the only route being held. The
  /// cap is there so a long session cannot grow this without limit, not because the ceiling
  /// is expected to be reached.
  final int _capacity;

  final DateTime Function() _now;

  /// Insertion-ordered, so the oldest use is the first key. Re-inserting on a hit is what
  /// makes that a least-recently-used order rather than the order things arrived in.
  final Map<String, _HeldResponse> _held = <String, _HeldResponse>{};

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final held = _take(options);
    if (held == null) {
      handler.next(options);
      return;
    }
    // Resolving skips the interceptors after this one, which is what should happen: nothing
    // leaves the device, so there is no token to attach and nothing to store a second time.
    handler.resolve(held.replayFor(options));
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _hold(response);
    handler.next(response);
  }

  /// Emptied when a session ends. Called by the auth controller rather than reacting to it,
  /// so the order is definite: nothing is left to read by the time the next reader arrives.
  void clear() => _held.clear();

  _HeldResponse? _take(RequestOptions options) {
    if (options.method != 'GET') {
      return null;
    }
    final key = options.uri.toString();
    final held = _held.remove(key);
    if (held == null) {
      return null;
    }
    if (held.hasExpiredBy(_now())) {
      return null;
    }
    return _held[key] = held;
  }

  void _hold(Response<dynamic> response) {
    final options = response.requestOptions;
    if (options.method != 'GET' || response.statusCode != 200) {
      return;
    }

    final key = options.uri.toString();
    // Dropped rather than left alone when the answer may not be kept: a route the deployment
    // has stopped marking cacheable must not go on being served from something it said once.
    _held.remove(key);

    final lifetime = _lifetimeFrom(response.headers.value(_cacheControlHeader));
    if (lifetime == null) {
      return;
    }

    _held[key] = _HeldResponse(response, expiresAt: _now().add(lifetime));
    while (_held.length > _capacity) {
      _held.remove(_held.keys.first);
    }
  }

  /// How long the server said this may be reused, or null for not at all.
  Duration? _lifetimeFrom(String? cacheControl) {
    if (cacheControl == null) {
      return null;
    }

    final directives = cacheControl.toLowerCase().split(',').map((part) => part.trim());
    Duration? lifetime;
    for (final directive in directives) {
      if (directive == 'no-store' || directive == 'no-cache') {
        return null;
      }
      if (directive.startsWith('max-age=')) {
        final seconds = int.tryParse(directive.substring('max-age='.length));
        // Nothing is held for `max-age=0`, and an unreadable one is treated as absent rather
        // than guessed at.
        if (seconds != null && seconds > 0) {
          lifetime = Duration(seconds: seconds);
        }
      }
    }
    return lifetime;
  }
}

class _HeldResponse {
  const _HeldResponse(this._response, {required this.expiresAt});

  final Response<dynamic> _response;
  final DateTime expiresAt;

  bool hasExpiredBy(DateTime now) => !now.isBefore(expiresAt);

  /// Carries the options of the request being answered, not the one that filled the cache,
  /// so anything reading the response back cannot be told about a call that never happened.
  Response<dynamic> replayFor(RequestOptions options) => Response<dynamic>(
    requestOptions: options,
    data: _response.data,
    statusCode: _response.statusCode,
    statusMessage: _response.statusMessage,
    headers: _response.headers,
  );
}
