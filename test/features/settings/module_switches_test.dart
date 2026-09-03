import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/features/auth/domain/auth_session.dart';
import 'package:nexus_library/src/features/auth/domain/auth_user.dart';
import 'package:nexus_library/src/features/settings/application/module_switches.dart';
import 'package:nexus_library/src/features/settings/data/settings_api.dart';
import 'package:nexus_library/src/features/settings/domain/module_preferences.dart';
import 'package:nexus_library/src/features/settings/domain/profile_update.dart';
import 'package:nexus_library/src/features/settings/domain/row_order.dart';

class _FakeSettingsApi implements SettingsApi {
  _FakeSettingsApi(this.stored);

  ModulePreferences stored;
  final List<List<MediaType>> replacements = <List<MediaType>>[];

  @override
  Future<ModulePreferences> modules() async => stored;

  @override
  Future<ModulePreferences> replaceModules(ModulePreferences preferences) async {
    replacements.add(preferences.disabled);
    stored = preferences;
    return preferences;
  }

  @override
  Future<AuthUser> updateProfile(ProfileUpdate update) => throw UnimplementedError();

  @override
  Future<AuthSession> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> exportAccount() => throw UnimplementedError();

  @override
  Future<void> deleteAccount(String password) => throw UnimplementedError();

  @override
  Future<RowOrder> favouriteRows() => throw UnimplementedError();

  @override
  Future<RowOrder> replaceFavouriteRows(RowOrder rows) => throw UnimplementedError();
}

void main() {
  late _FakeSettingsApi api;
  late ProviderContainer container;

  ProviderContainer containerWith(ModulePreferences stored) {
    api = _FakeSettingsApi(stored);
    return ProviderContainer(overrides: [settingsApiProvider.overrideWithValue(api)]);
  }

  tearDown(() => container.dispose());

  test('switching one module off keeps the ones already off', () async {
    container = containerWith(
      const ModulePreferences(disabled: <MediaType>[MediaType.manga]),
    );

    await container
        .read(moduleSwitchesProvider.notifier)
        .setEnabled(MediaType.book, enabled: false);

    expect(api.replacements.single, containsAll(<MediaType>[MediaType.manga, MediaType.book]));
    expect(container.read(moduleSwitchesProvider).value!.isEnabled(MediaType.book), isFalse);
  });

  test('switching one back on leaves the rest alone', () async {
    container = containerWith(
      const ModulePreferences(disabled: <MediaType>[MediaType.manga, MediaType.book]),
    );

    await container
        .read(moduleSwitchesProvider.notifier)
        .setEnabled(MediaType.manga, enabled: true);

    expect(api.replacements.single, <MediaType>[MediaType.book]);
  });

  test('reads the stored set before changing it, never assuming an empty one', () async {
    container = containerWith(
      const ModulePreferences(disabled: <MediaType>[MediaType.movie]),
    );

    // Deliberately not loaded first: the notifier has to fetch before it can replace, or the
    // write would switch every other module back on.
    await container
        .read(moduleSwitchesProvider.notifier)
        .setEnabled(MediaType.show, enabled: false);

    expect(api.replacements.single, containsAll(<MediaType>[MediaType.movie, MediaType.show]));
  });
}
