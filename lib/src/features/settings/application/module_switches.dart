import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_type.dart';
import '../data/settings_api.dart';
import '../domain/module_preferences.dart';

part 'module_switches.g.dart';

/// Which media types the reader has switched off.
///
/// Kept alive: home, browse and search all ask, and it changes only when the reader changes
/// it, so paying for it once a launch is enough.
@Riverpod(keepAlive: true)
class ModuleSwitches extends _$ModuleSwitches {
  @override
  Future<ModulePreferences> build() => ref.watch(settingsApiProvider).modules();

  Future<void> setEnabled(MediaType mediaType, {required bool enabled}) async {
    // Loads the stored set before changing it: this endpoint replaces the whole arrangement,
    // so acting on a set that was never read would switch other modules back on.
    final disabled = <MediaType>{...(await future).disabled};
    if (enabled) {
      disabled.remove(mediaType);
    } else {
      disabled.add(mediaType);
    }
    await replace(ModulePreferences(disabled: disabled.toList()));
  }

  Future<void> replace(ModulePreferences preferences) async {
    state = AsyncData<ModulePreferences>(
      await ref.read(settingsApiProvider).replaceModules(preferences),
    );
  }
}
