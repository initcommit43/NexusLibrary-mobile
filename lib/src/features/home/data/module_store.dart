import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'module_store.g.dart';

/// Where the last module the reader was in survives a launch.
///
/// Local rather than server-side: which shelf someone was looking at on this phone is not
/// something their laptop needs to agree about, and asking the server for it would put a round
/// trip in front of the first screen.
class ModuleStore {
  ModuleStore({SharedPreferencesAsync? preferences})
      : _preferences = preferences ?? SharedPreferencesAsync();

  static const String _moduleKey = 'nexus.home.module';

  final SharedPreferencesAsync _preferences;

  /// Null for a reader who has not been anywhere yet, which the caller resolves to the first
  /// module rather than to nothing.
  Future<String?> read() => _preferences.getString(_moduleKey);

  Future<void> write(String slug) => _preferences.setString(_moduleKey, slug);
}

@Riverpod(keepAlive: true)
ModuleStore moduleStore(Ref ref) => ModuleStore();
