import 'package:nexus_library/src/features/library/data/view_mode_store.dart';
import 'package:nexus_library/src/features/library/domain/library_view.dart';

/// The view choice, held in memory rather than on a platform channel.
class FakeViewModeStore implements ViewModeStore {
  FakeViewModeStore({this.stored, this.failsToWrite = false});

  LibraryView? stored;
  bool failsToWrite;

  @override
  Future<LibraryView?> read() async => stored;

  @override
  Future<void> write(LibraryView view) async {
    if (failsToWrite) {
      throw Exception('no room on the device');
    }
    stored = view;
  }
}
