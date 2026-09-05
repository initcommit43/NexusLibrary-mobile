import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/module_store.dart';
import '../domain/nexus_module.dart';

part 'current_module.g.dart';

/// Which module the home page is showing.
///
/// Opening the app lands on the module last used rather than asking: someone who tracks anime
/// opens this to see what aired, and a picker between them and that answer is a toll on every
/// launch. The picker is still reachable from the header for the times they do want to move.
///
/// Kept alive: home, browse and search all ask, and it changes only when the reader moves.
@Riverpod(keepAlive: true)
class CurrentModule extends _$CurrentModule {
  @override
  Future<NexusModule> build() async {
    // An unreadable or unrecognised slug falls back rather than failing: the stored value is a
    // convenience, and a build that has never heard of it should still open.
    return moduleForSlug(await ref.watch(moduleStoreProvider).read()) ?? nexusModules.first;
  }

  /// Applied before it is written down. A choice that cannot reach the disk still holds for
  /// this launch, which is a smaller loss than refusing to move.
  Future<void> choose(NexusModule module) async {
    state = AsyncData<NexusModule>(module);
    await ref.read(moduleStoreProvider).write(module.slug);
  }
}
