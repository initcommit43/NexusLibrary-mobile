import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/update/application/build_support.dart';
import 'package:nexus_library/src/features/update/data/client_version_api.dart';
import 'package:nexus_library/src/features/update/domain/app_version.dart';

class _FakeClientVersionApi implements ClientVersionApi {
  _FakeClientVersionApi({this.minimum, this.failWith});

  final AppVersion? minimum;
  final ApiFailure? failWith;

  @override
  Future<AppVersion?> minimumSupported() async {
    final failure = failWith;
    if (failure != null) {
      throw failure;
    }
    return minimum;
  }
}

Future<bool> supported({
  AppVersion? installed = const AppVersion(1, 0, 0),
  AppVersion? minimum,
  ApiFailure? failWith,
}) async {
  final container = ProviderContainer(
    overrides: [
      installedVersionProvider.overrideWith((ref) async => installed),
      clientVersionApiProvider.overrideWithValue(
        _FakeClientVersionApi(minimum: minimum, failWith: failWith),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container.read(buildIsSupportedProvider.future);
}

void main() {
  test('a build newer than the minimum is supported', () async {
    expect(await supported(minimum: const AppVersion(0, 9, 0)), isTrue);
  });

  test('a build exactly at the minimum is supported', () async {
    expect(await supported(minimum: const AppVersion(1, 0, 0)), isTrue);
  });

  test('a build older than the minimum is not', () async {
    expect(await supported(minimum: const AppVersion(1, 1, 0)), isFalse);
  });

  test('an unreachable server leaves the app usable', () async {
    expect(
      await supported(
        minimum: const AppVersion(9, 9, 9),
        failWith: const NetworkFailure('offline'),
      ),
      isTrue,
    );
  });

  test('a refused request leaves the app usable', () async {
    expect(
      await supported(failWith: const ServerFailure('nope', status: 500)),
      isTrue,
    );
  });

  test('a minimum this build cannot read leaves the app usable', () async {
    expect(await supported(), isTrue);
  });

  test('an unreadable installed version leaves the app usable', () async {
    expect(await supported(installed: null, minimum: const AppVersion(9, 9, 9)), isTrue);
  });

  test('anything else thrown on the way still leaves the app usable', () async {
    final container = ProviderContainer(
      overrides: [
        installedVersionProvider.overrideWith((ref) async => const AppVersion(1, 0, 0)),
        clientVersionApiProvider.overrideWithValue(
          _ThrowingApi(DioException(requestOptions: RequestOptions())),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(await container.read(buildIsSupportedProvider.future), isTrue);
  });
}

class _ThrowingApi implements ClientVersionApi {
  _ThrowingApi(this.error);

  final Object error;

  @override
  Future<AppVersion?> minimumSupported() async => throw error;
}
