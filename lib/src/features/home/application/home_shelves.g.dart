// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_shelves.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every row on the home page, for the module the reader is in.
///
/// Ordered the way the web orders it: what is about to air, then what they are partway
/// through, then the catalogue rows the adapters nominate. That order is the point of the
/// page — the first screen answers "is there anything for me tonight" before it answers
/// "what else is there".

@ProviderFor(homeShelves)
final homeShelvesProvider = HomeShelvesProvider._();

/// Every row on the home page, for the module the reader is in.
///
/// Ordered the way the web orders it: what is about to air, then what they are partway
/// through, then the catalogue rows the adapters nominate. That order is the point of the
/// page — the first screen answers "is there anything for me tonight" before it answers
/// "what else is there".

final class HomeShelvesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<HomeShelf>>,
          List<HomeShelf>,
          FutureOr<List<HomeShelf>>
        >
    with $FutureModifier<List<HomeShelf>>, $FutureProvider<List<HomeShelf>> {
  /// Every row on the home page, for the module the reader is in.
  ///
  /// Ordered the way the web orders it: what is about to air, then what they are partway
  /// through, then the catalogue rows the adapters nominate. That order is the point of the
  /// page — the first screen answers "is there anything for me tonight" before it answers
  /// "what else is there".
  HomeShelvesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeShelvesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeShelvesHash();

  @$internal
  @override
  $FutureProviderElement<List<HomeShelf>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<HomeShelf>> create(Ref ref) {
    return homeShelves(ref);
  }
}

String _$homeShelvesHash() => r'5e93b18ccc4008d79bc2f01179d8d149f5b152ef';
