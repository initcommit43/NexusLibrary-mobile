// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favourite_rows.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The order the reader's favourite rows are shown in, and which of them are paired.

@ProviderFor(FavouriteRows)
final favouriteRowsProvider = FavouriteRowsProvider._();

/// The order the reader's favourite rows are shown in, and which of them are paired.
final class FavouriteRowsProvider
    extends $AsyncNotifierProvider<FavouriteRows, RowOrder> {
  /// The order the reader's favourite rows are shown in, and which of them are paired.
  FavouriteRowsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favouriteRowsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favouriteRowsHash();

  @$internal
  @override
  FavouriteRows create() => FavouriteRows();
}

String _$favouriteRowsHash() => r'f2457f2d43c72ab6e02e844b5536af95bd3f6abc';

/// The order the reader's favourite rows are shown in, and which of them are paired.

abstract class _$FavouriteRows extends $AsyncNotifier<RowOrder> {
  FutureOr<RowOrder> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<RowOrder>, RowOrder>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<RowOrder>, RowOrder>,
              AsyncValue<RowOrder>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
