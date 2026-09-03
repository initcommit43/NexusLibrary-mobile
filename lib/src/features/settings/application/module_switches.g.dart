// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'module_switches.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Which media types the reader has switched off.
///
/// Kept alive: home, browse and search all ask, and it changes only when the reader changes
/// it, so paying for it once a launch is enough.

@ProviderFor(ModuleSwitches)
final moduleSwitchesProvider = ModuleSwitchesProvider._();

/// Which media types the reader has switched off.
///
/// Kept alive: home, browse and search all ask, and it changes only when the reader changes
/// it, so paying for it once a launch is enough.
final class ModuleSwitchesProvider
    extends $AsyncNotifierProvider<ModuleSwitches, ModulePreferences> {
  /// Which media types the reader has switched off.
  ///
  /// Kept alive: home, browse and search all ask, and it changes only when the reader changes
  /// it, so paying for it once a launch is enough.
  ModuleSwitchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'moduleSwitchesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$moduleSwitchesHash();

  @$internal
  @override
  ModuleSwitches create() => ModuleSwitches();
}

String _$moduleSwitchesHash() => r'5879ab22db6e89d72e0e1ce4f065a8ac71e687e5';

/// Which media types the reader has switched off.
///
/// Kept alive: home, browse and search all ask, and it changes only when the reader changes
/// it, so paying for it once a launch is enough.

abstract class _$ModuleSwitches extends $AsyncNotifier<ModulePreferences> {
  FutureOr<ModulePreferences> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<ModulePreferences>, ModulePreferences>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ModulePreferences>, ModulePreferences>,
              AsyncValue<ModulePreferences>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
