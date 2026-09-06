import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/settings/application/account_controller.dart';
import 'package:nexus_library/src/features/settings/data/settings_api.dart';
import 'package:nexus_library/src/features/settings/domain/profile_update.dart';

import 'settings_fakes.dart';

void main() {
  late FakeSettingsApi api;
  late SpyAuthController auth;
  late ProviderContainer container;

  setUp(() {
    api = FakeSettingsApi();
    auth = SpyAuthController();
    container = ProviderContainer(
      overrides: [
        settingsApiProvider.overrideWithValue(api),
        authControllerProvider.overrideWith(() => auth),
      ],
    );
    addTearDown(container.dispose);
  });

  test('hands a renamed account back to the only thing that may hold it', () async {
    await container
        .read(accountControllerProvider.notifier)
        .updateProfile(const ProfileUpdate(username: 'newname'));

    expect(auth.recorded, renamedReader);
  });

  test('keeps the session a password change issues in its place', () async {
    await container
        .read(accountControllerProvider.notifier)
        .changePassword(currentPassword: 'old-one-here', newPassword: 'a-longer-new-one');

    expect(auth.adopted?.refreshToken, 'refresh-2');
  });

  test('drops the session once the account is gone', () async {
    await container.read(accountControllerProvider.notifier).deleteAccount('correct-horse');

    expect(auth.sessionsForgotten, 1);
  });

  test('keeps the reader signed in when deletion is refused', () async {
    api.refuseWith = const ServerFailure('That password is wrong.', status: 401);

    await expectLater(
      container.read(accountControllerProvider.notifier).deleteAccount('wrong'),
      throwsA(isA<ServerFailure>()),
    );
    expect(auth.sessionsForgotten, 0);
  });

  test('hands the export straight back', () async {
    final data = await container.read(accountControllerProvider.notifier).export();

    expect(data['exportedAt'], '2026-09-03');
  });
}
