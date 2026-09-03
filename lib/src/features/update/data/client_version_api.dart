import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/json_endpoints.dart';
import '../domain/app_version.dart';

part 'client_version_api.g.dart';

/// The oldest build this deployment still answers to.
///
/// Public by design on the server, and one value for both platforms: the app compares its own
/// version and decides. It is the only way to retire an API shape once builds are installed
/// on phones nobody controls.
class ClientVersionApi {
  ClientVersionApi(this._dio);

  final Dio _dio;

  Future<AppVersion?> minimumSupported() => sendJson(
    () => _dio.get<dynamic>('/client-version'),
    (body) => oneJson(body, (json) => AppVersion.tryParse('${json['minimumVersion']}')),
  );
}

@Riverpod(keepAlive: true)
ClientVersionApi clientVersionApi(Ref ref) => ClientVersionApi(ref.watch(apiClientProvider));
