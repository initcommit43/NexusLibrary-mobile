import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/library_view.dart';

part 'view_mode_store.g.dart';

/// Where the reader's choice of grid or list survives a launch.
///
/// Local rather than server-side, for the reason the theme is: the deployment stores no view
/// preference for anybody, and asking it how to draw a screen would put a round trip in front
/// of the first frame.
class ViewModeStore {
  ViewModeStore({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const String _viewKey = 'nexus.library.view';

  final SharedPreferencesAsync _preferences;

  /// Null for a reader who has never chosen. Anything unrecognised counts as unset too,
  /// including a value written by a build newer than this one.
  Future<LibraryView?> read() async => switch (await _preferences.getString(_viewKey)) {
    'grid' => LibraryView.grid,
    'list' => LibraryView.list,
    _ => null,
  };

  Future<void> write(LibraryView view) => _preferences.setString(_viewKey, view.name);
}

@Riverpod(keepAlive: true)
ViewModeStore viewModeStore(Ref ref) => ViewModeStore();
