// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Everything the reader is tracking.
///
/// Writes return the row the server saved and it is folded into the list in place: no
/// mutation puts the whole library back into loading, because one card changing status must
/// not blank the screen it sits on. Failures are left to the caller — a screen that started
/// the write is the only thing that knows where to say so.

@ProviderFor(Library)
final libraryProvider = LibraryProvider._();

/// Everything the reader is tracking.
///
/// Writes return the row the server saved and it is folded into the list in place: no
/// mutation puts the whole library back into loading, because one card changing status must
/// not blank the screen it sits on. Failures are left to the caller — a screen that started
/// the write is the only thing that knows where to say so.
final class LibraryProvider
    extends $AsyncNotifierProvider<Library, List<TrackedItem>> {
  /// Everything the reader is tracking.
  ///
  /// Writes return the row the server saved and it is folded into the list in place: no
  /// mutation puts the whole library back into loading, because one card changing status must
  /// not blank the screen it sits on. Failures are left to the caller — a screen that started
  /// the write is the only thing that knows where to say so.
  LibraryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryHash();

  @$internal
  @override
  Library create() => Library();
}

String _$libraryHash() => r'bfc61be52b718ae98e4d99668a7d8035bb210a7c';

/// Everything the reader is tracking.
///
/// Writes return the row the server saved and it is folded into the list in place: no
/// mutation puts the whole library back into loading, because one card changing status must
/// not blank the screen it sits on. Failures are left to the caller — a screen that started
/// the write is the only thing that knows where to say so.

abstract class _$Library extends $AsyncNotifier<List<TrackedItem>> {
  FutureOr<List<TrackedItem>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<TrackedItem>>, List<TrackedItem>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<TrackedItem>>, List<TrackedItem>>,
              AsyncValue<List<TrackedItem>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// One entry, read on its own. The library list is not a substitute: a detail screen can be
/// opened from a notification with nothing else loaded.

@ProviderFor(entry)
final entryProvider = EntryFamily._();

/// One entry, read on its own. The library list is not a substitute: a detail screen can be
/// opened from a notification with nothing else loaded.

final class EntryProvider
    extends
        $FunctionalProvider<
          AsyncValue<TrackedItem>,
          TrackedItem,
          FutureOr<TrackedItem>
        >
    with $FutureModifier<TrackedItem>, $FutureProvider<TrackedItem> {
  /// One entry, read on its own. The library list is not a substitute: a detail screen can be
  /// opened from a notification with nothing else loaded.
  EntryProvider._({
    required EntryFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'entryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$entryHash();

  @override
  String toString() {
    return r'entryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<TrackedItem> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TrackedItem> create(Ref ref) {
    final argument = this.argument as int;
    return entry(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is EntryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$entryHash() => r'23f7060cdad5e22dba3d96c08df73a1e80b25acd';

/// One entry, read on its own. The library list is not a substitute: a detail screen can be
/// opened from a notification with nothing else loaded.

final class EntryFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<TrackedItem>, int> {
  EntryFamily._()
    : super(
        retry: null,
        name: r'entryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One entry, read on its own. The library list is not a substitute: a detail screen can be
  /// opened from a notification with nothing else loaded.

  EntryProvider call(int entryId) =>
      EntryProvider._(argument: entryId, from: this);

  @override
  String toString() => r'entryProvider';
}
