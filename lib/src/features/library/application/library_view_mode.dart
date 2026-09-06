import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/view_mode_store.dart';
import '../domain/library_view.dart';

part 'library_view_mode.g.dart';

/// Which way the library is drawn, and the memory of it between launches.
///
/// Kept alive: it is read once when the library builds and changes only when the reader
/// changes it.
@Riverpod(keepAlive: true)
class LibraryViewMode extends _$LibraryViewMode {
  @override
  Future<LibraryView> build() async =>
      await ref.watch(viewModeStoreProvider).read() ?? LibraryView.grid;

  /// Applied before it is written down, like the theme choice: a preference that cannot reach
  /// the disk still holds for this launch, so the failure is worth reporting but not worth
  /// undoing the choice for.
  Future<void> choose(LibraryView view) async {
    state = AsyncData<LibraryView>(view);
    await ref.read(viewModeStoreProvider).write(view);
  }
}
