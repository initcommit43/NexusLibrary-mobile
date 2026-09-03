import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/auth/domain/auth_session.dart';
import 'package:nexus_library/src/features/auth/domain/auth_user.dart';
import 'package:nexus_library/src/features/settings/application/account_controller.dart';
import 'package:nexus_library/src/features/settings/data/settings_api.dart';
import 'package:nexus_library/src/features/settings/domain/module_preferences.dart';
import 'package:nexus_library/src/features/settings/domain/profile_update.dart';
import 'package:nexus_library/src/features/settings/domain/row_order.dart';

const AuthUser _reader = AuthUser(id: 1, email: 'reader@example.com', username: 'reader');
const AuthUser _renamed = AuthUser(id: 1, email: 'reader@example.com', username: 'newname');

const AuthSession _rotated = AuthSession(
  accessToken: 'access-2',
  refreshToken: 'refresh-2',
  user: _reader,
);

class _FakeSettingsApi implements SettingsApi {
  ApiFailure? refuseWith;

  @override
  Future<AuthUser> updateProfile(ProfileUpdate update) async {
    _refuseIfAsked();
    return _renamed;
  }

  @override
  Future<AuthSession> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _refuseIfAsked();
    return _rotated;
  }

  @override
  Future<Map<String, dynamic>> exportAccount() async =>
      <String, dynamic>{'exportedAt': '2026-09-03'};

  @override
  Future<void> deleteAccount(String password) async => _refuseIfAsked();

  @override
  Future<ModulePreferences> modules() async => const ModulePreferences();

  @override
  Future<ModulePreferences> replaceModules(ModulePreferences preferences) async =>
      preferences;

  @override
  Future<RowOrder> favouriteRows() async => const RowOrder();

  @override
  Future<RowOrder> replaceFavouriteRows(RowOrder rows) async => rows;

  void _refuseIfAsked() {
    final refusal = refuseWith;
    if (refusal != null) {
      throw refusal;
    }
  }
}

/// Records what the account controller asks of the session, which is the whole point of
/// routing these through the auth controller rather than writing tokens from settings.
class _SpyAuthController extends AuthController {
  AuthSession? adopted;
  AuthUser? recorded;
  int sessionsForgotten = 0;

  @override
  Future<AuthUser?> build() async => _reader;

  @override
  Future<void> adoptSession(AuthSession session) async => adopted = session;

  @override
  void adoptUser(AuthUser user) => recorded = user;

  @override
  Future<void> handleSessionLost() async => sessionsForgotten++;
}

void main() {
  late _FakeSettingsApi api;
  late _SpyAuthController auth;
  late ProviderContainer container;

  setUp(() {
    api = _FakeSettingsApi();
    auth = _SpyAuthController();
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

    expect(auth.recorded, _renamed);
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
