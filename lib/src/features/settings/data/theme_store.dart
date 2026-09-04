import 'package:flutter/material.dart' show ThemeMode;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'theme_store.g.dart';

/// Where the reader's theme choice survives a launch.
///
/// Local rather than server-side, and deliberately so: the deployment stores no theme for
/// anybody, the web keeps its own in `localStorage`, and a preference about this screen has
/// no business costing a round trip before the first frame.
///
/// Not the keychain. That is for the refresh token; a theme is not a secret, and putting it
/// behind an unlock would only make launch slower.
class ThemeStore {
  ThemeStore({SharedPreferencesAsync? preferences})
      : _preferences = preferences ?? SharedPreferencesAsync();

  static const String _themeKey = 'nexus.theme';

  final SharedPreferencesAsync _preferences;

  /// Null for a reader who has never chosen, which is not the same as light: until someone
  /// opts out the app follows the OS, exactly as the web does.
  Future<ThemeMode?> read() async => _decode(await _preferences.getString(_themeKey));

  /// Following the OS is stored as the absence of a choice rather than as a value of its own,
  /// so there is one meaning of "unset" instead of two that could disagree.
  Future<void> write(ThemeMode mode) => mode == ThemeMode.system
      ? _preferences.remove(_themeKey)
      : _preferences.setString(_themeKey, mode.name);

  /// Anything unrecognised is treated as unset — including a value written by a build newer
  /// than this one, which is what a downgrade leaves behind.
  ThemeMode? _decode(String? stored) => switch (stored) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => null,
  };
}

@Riverpod(keepAlive: true)
ThemeStore themeStore(Ref ref) => ThemeStore();
