// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_module.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Which module the home page is showing.
///
/// Opening the app lands on the module last used rather than asking: someone who tracks anime
/// opens this to see what aired, and a picker between them and that answer is a toll on every
/// launch. The picker is still reachable from the header for the times they do want to move.
///
/// Kept alive: home, browse and search all ask, and it changes only when the reader moves.

@ProviderFor(CurrentModule)
final currentModuleProvider = CurrentModuleProvider._();

/// Which module the home page is showing.
///
/// Opening the app lands on the module last used rather than asking: someone who tracks anime
/// opens this to see what aired, and a picker between them and that answer is a toll on every
/// launch. The picker is still reachable from the header for the times they do want to move.
///
/// Kept alive: home, browse and search all ask, and it changes only when the reader moves.
final class CurrentModuleProvider
    extends $AsyncNotifierProvider<CurrentModule, NexusModule> {
  /// Which module the home page is showing.
  ///
  /// Opening the app lands on the module last used rather than asking: someone who tracks anime
  /// opens this to see what aired, and a picker between them and that answer is a toll on every
  /// launch. The picker is still reachable from the header for the times they do want to move.
  ///
  /// Kept alive: home, browse and search all ask, and it changes only when the reader moves.
  CurrentModuleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentModuleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentModuleHash();

  @$internal
  @override
  CurrentModule create() => CurrentModule();
}

String _$currentModuleHash() => r'6fea88aedac173a0cba8e84e8dd5db3a0b824549';

/// Which module the home page is showing.
///
/// Opening the app lands on the module last used rather than asking: someone who tracks anime
/// opens this to see what aired, and a picker between them and that answer is a toll on every
/// launch. The picker is still reachable from the header for the times they do want to move.
///
/// Kept alive: home, browse and search all ask, and it changes only when the reader moves.

abstract class _$CurrentModule extends $AsyncNotifier<NexusModule> {
  FutureOr<NexusModule> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NexusModule>, NexusModule>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NexusModule>, NexusModule>,
              AsyncValue<NexusModule>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
