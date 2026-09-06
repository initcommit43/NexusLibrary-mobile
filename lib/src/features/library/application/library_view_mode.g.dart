// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_view_mode.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Which way the library is drawn, and the memory of it between launches.
///
/// Kept alive: it is read once when the library builds and changes only when the reader
/// changes it.

@ProviderFor(LibraryViewMode)
final libraryViewModeProvider = LibraryViewModeProvider._();

/// Which way the library is drawn, and the memory of it between launches.
///
/// Kept alive: it is read once when the library builds and changes only when the reader
/// changes it.
final class LibraryViewModeProvider
    extends $AsyncNotifierProvider<LibraryViewMode, LibraryView> {
  /// Which way the library is drawn, and the memory of it between launches.
  ///
  /// Kept alive: it is read once when the library builds and changes only when the reader
  /// changes it.
  LibraryViewModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryViewModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryViewModeHash();

  @$internal
  @override
  LibraryViewMode create() => LibraryViewMode();
}

String _$libraryViewModeHash() => r'39cf9bdb49b79b95261b5b1d2db15b28cc41a8ac';

/// Which way the library is drawn, and the memory of it between launches.
///
/// Kept alive: it is read once when the library builds and changes only when the reader
/// changes it.

abstract class _$LibraryViewMode extends $AsyncNotifier<LibraryView> {
  FutureOr<LibraryView> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<LibraryView>, LibraryView>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<LibraryView>, LibraryView>,
              AsyncValue<LibraryView>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
