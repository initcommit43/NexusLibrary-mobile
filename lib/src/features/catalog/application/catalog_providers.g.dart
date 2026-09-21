// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Search hits for one query. Autodisposing: a search is a question asked once, and holding
/// every one a reader ever typed would be a memory leak with a spelling.

@ProviderFor(mediaSearch)
final mediaSearchProvider = MediaSearchFamily._();

/// Search hits for one query. Autodisposing: a search is a question asked once, and holding
/// every one a reader ever typed would be a memory leak with a spelling.

final class MediaSearchProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SearchResult>>,
          List<SearchResult>,
          FutureOr<List<SearchResult>>
        >
    with
        $FutureModifier<List<SearchResult>>,
        $FutureProvider<List<SearchResult>> {
  /// Search hits for one query. Autodisposing: a search is a question asked once, and holding
  /// every one a reader ever typed would be a memory leak with a spelling.
  MediaSearchProvider._({
    required MediaSearchFamily super.from,
    required (MediaType, String) super.argument,
  }) : super(
         retry: null,
         name: r'mediaSearchProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$mediaSearchHash();

  @override
  String toString() {
    return r'mediaSearchProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<SearchResult>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SearchResult>> create(Ref ref) {
    final argument = this.argument as (MediaType, String);
    return mediaSearch(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is MediaSearchProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$mediaSearchHash() => r'f2953d3abcc28c758198ea40123a99781289b605';

/// Search hits for one query. Autodisposing: a search is a question asked once, and holding
/// every one a reader ever typed would be a memory leak with a spelling.

final class MediaSearchFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<SearchResult>>,
          (MediaType, String)
        > {
  MediaSearchFamily._()
    : super(
        retry: null,
        name: r'mediaSearchProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Search hits for one query. Autodisposing: a search is a question asked once, and holding
  /// every one a reader ever typed would be a memory leak with a spelling.

  MediaSearchProvider call(MediaType mediaType, String query) =>
      MediaSearchProvider._(argument: (mediaType, query), from: this);

  @override
  String toString() => r'mediaSearchProvider';
}

/// One title, tracked or not.

@ProviderFor(mediaDetail)
final mediaDetailProvider = MediaDetailFamily._();

/// One title, tracked or not.

final class MediaDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<MediaDetail>,
          MediaDetail,
          FutureOr<MediaDetail>
        >
    with $FutureModifier<MediaDetail>, $FutureProvider<MediaDetail> {
  /// One title, tracked or not.
  MediaDetailProvider._({
    required MediaDetailFamily super.from,
    required (Source, String) super.argument,
  }) : super(
         retry: null,
         name: r'mediaDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$mediaDetailHash();

  @override
  String toString() {
    return r'mediaDetailProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<MediaDetail> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MediaDetail> create(Ref ref) {
    final argument = this.argument as (Source, String);
    return mediaDetail(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is MediaDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$mediaDetailHash() => r'1d297fc8d6fdfd741d4c2db55bc8d04454d36c12';

/// One title, tracked or not.

final class MediaDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<MediaDetail>, (Source, String)> {
  MediaDetailFamily._()
    : super(
        retry: null,
        name: r'mediaDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One title, tracked or not.

  MediaDetailProvider call(Source source, String externalId) =>
      MediaDetailProvider._(argument: (source, externalId), from: this);

  @override
  String toString() => r'mediaDetailProvider';
}

/// A game's achievements, fetched only where the shared item is not already carrying them.
///
/// Autodisposing, and quiet when it fails: no achievements is the ordinary answer for plenty
/// of games, and an error about one is worse than the silence.

@ProviderFor(mediaAchievements)
final mediaAchievementsProvider = MediaAchievementsFamily._();

/// A game's achievements, fetched only where the shared item is not already carrying them.
///
/// Autodisposing, and quiet when it fails: no achievements is the ordinary answer for plenty
/// of games, and an error about one is worse than the silence.

final class MediaAchievementsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Achievement>>,
          List<Achievement>,
          FutureOr<List<Achievement>>
        >
    with
        $FutureModifier<List<Achievement>>,
        $FutureProvider<List<Achievement>> {
  /// A game's achievements, fetched only where the shared item is not already carrying them.
  ///
  /// Autodisposing, and quiet when it fails: no achievements is the ordinary answer for plenty
  /// of games, and an error about one is worse than the silence.
  MediaAchievementsProvider._({
    required MediaAchievementsFamily super.from,
    required (Source, String) super.argument,
  }) : super(
         retry: null,
         name: r'mediaAchievementsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$mediaAchievementsHash();

  @override
  String toString() {
    return r'mediaAchievementsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<Achievement>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Achievement>> create(Ref ref) {
    final argument = this.argument as (Source, String);
    return mediaAchievements(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is MediaAchievementsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$mediaAchievementsHash() => r'ac01e7a1f506e9181cebb2b347455f46418895c0';

/// A game's achievements, fetched only where the shared item is not already carrying them.
///
/// Autodisposing, and quiet when it fails: no achievements is the ordinary answer for plenty
/// of games, and an error about one is worse than the silence.

final class MediaAchievementsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<Achievement>>,
          (Source, String)
        > {
  MediaAchievementsFamily._()
    : super(
        retry: null,
        name: r'mediaAchievementsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A game's achievements, fetched only where the shared item is not already carrying them.
  ///
  /// Autodisposing, and quiet when it fails: no achievements is the ordinary answer for plenty
  /// of games, and an error about one is worse than the silence.

  MediaAchievementsProvider call(Source source, String externalId) =>
      MediaAchievementsProvider._(argument: (source, externalId), from: this);

  @override
  String toString() => r'mediaAchievementsProvider';
}

/// The rows a media type offers. Kept alive: it is the same answer for everybody and changes
/// only when an adapter does, so paying for it once per launch is enough.

@ProviderFor(browseShelves)
final browseShelvesProvider = BrowseShelvesFamily._();

/// The rows a media type offers. Kept alive: it is the same answer for everybody and changes
/// only when an adapter does, so paying for it once per launch is enough.

final class BrowseShelvesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BrowseShelf>>,
          List<BrowseShelf>,
          FutureOr<List<BrowseShelf>>
        >
    with
        $FutureModifier<List<BrowseShelf>>,
        $FutureProvider<List<BrowseShelf>> {
  /// The rows a media type offers. Kept alive: it is the same answer for everybody and changes
  /// only when an adapter does, so paying for it once per launch is enough.
  BrowseShelvesProvider._({
    required BrowseShelvesFamily super.from,
    required MediaType super.argument,
  }) : super(
         retry: null,
         name: r'browseShelvesProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$browseShelvesHash();

  @override
  String toString() {
    return r'browseShelvesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<BrowseShelf>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<BrowseShelf>> create(Ref ref) {
    final argument = this.argument as MediaType;
    return browseShelves(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BrowseShelvesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$browseShelvesHash() => r'aca869b9de5240fcddd7e64674ebcc232c7493de';

/// The rows a media type offers. Kept alive: it is the same answer for everybody and changes
/// only when an adapter does, so paying for it once per launch is enough.

final class BrowseShelvesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<BrowseShelf>>, MediaType> {
  BrowseShelvesFamily._()
    : super(
        retry: null,
        name: r'browseShelvesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The rows a media type offers. Kept alive: it is the same answer for everybody and changes
  /// only when an adapter does, so paying for it once per launch is enough.

  BrowseShelvesProvider call(MediaType mediaType) =>
      BrowseShelvesProvider._(argument: mediaType, from: this);

  @override
  String toString() => r'browseShelvesProvider';
}

/// One page of one shelf.

@ProviderFor(browsePage)
final browsePageProvider = BrowsePageFamily._();

/// One page of one shelf.

final class BrowsePageProvider
    extends
        $FunctionalProvider<
          AsyncValue<BrowsePage>,
          BrowsePage,
          FutureOr<BrowsePage>
        >
    with $FutureModifier<BrowsePage>, $FutureProvider<BrowsePage> {
  /// One page of one shelf.
  BrowsePageProvider._({
    required BrowsePageFamily super.from,
    required (MediaType, String, int) super.argument,
  }) : super(
         retry: null,
         name: r'browsePageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$browsePageHash();

  @override
  String toString() {
    return r'browsePageProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<BrowsePage> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<BrowsePage> create(Ref ref) {
    final argument = this.argument as (MediaType, String, int);
    return browsePage(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is BrowsePageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$browsePageHash() => r'ca6b25728fa743c2372b93b47824a44c623ce004';

/// One page of one shelf.

final class BrowsePageFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<BrowsePage>,
          (MediaType, String, int)
        > {
  BrowsePageFamily._()
    : super(
        retry: null,
        name: r'browsePageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One page of one shelf.

  BrowsePageProvider call(MediaType mediaType, String shelf, int page) =>
      BrowsePageProvider._(argument: (mediaType, shelf, page), from: this);

  @override
  String toString() => r'browsePageProvider';
}

/// The controls a media type's browse page offers. Kept alive for the reason the shelves are:
/// the option lists are the same for everybody and do not change within a session.

@ProviderFor(browseFilters)
final browseFiltersProvider = BrowseFiltersFamily._();

/// The controls a media type's browse page offers. Kept alive for the reason the shelves are:
/// the option lists are the same for everybody and do not change within a session.

final class BrowseFiltersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FilterField>>,
          List<FilterField>,
          FutureOr<List<FilterField>>
        >
    with
        $FutureModifier<List<FilterField>>,
        $FutureProvider<List<FilterField>> {
  /// The controls a media type's browse page offers. Kept alive for the reason the shelves are:
  /// the option lists are the same for everybody and do not change within a session.
  BrowseFiltersProvider._({
    required BrowseFiltersFamily super.from,
    required MediaType super.argument,
  }) : super(
         retry: null,
         name: r'browseFiltersProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$browseFiltersHash();

  @override
  String toString() {
    return r'browseFiltersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<FilterField>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<FilterField>> create(Ref ref) {
    final argument = this.argument as MediaType;
    return browseFilters(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BrowseFiltersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$browseFiltersHash() => r'c989521f345228d5d459b68e3150381ead252d36';

/// The controls a media type's browse page offers. Kept alive for the reason the shelves are:
/// the option lists are the same for everybody and do not change within a session.

final class BrowseFiltersFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<FilterField>>, MediaType> {
  BrowseFiltersFamily._()
    : super(
        retry: null,
        name: r'browseFiltersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The controls a media type's browse page offers. Kept alive for the reason the shelves are:
  /// the option lists are the same for everybody and do not change within a session.

  BrowseFiltersProvider call(MediaType mediaType) =>
      BrowseFiltersProvider._(argument: mediaType, from: this);

  @override
  String toString() => r'browseFiltersProvider';
}

/// One page of a narrowed browse grid. Autodisposing, like a search: a combination of filters
/// is one reader's passing question rather than a shared answer worth holding.

@ProviderFor(discoverPage)
final discoverPageProvider = DiscoverPageFamily._();

/// One page of a narrowed browse grid. Autodisposing, like a search: a combination of filters
/// is one reader's passing question rather than a shared answer worth holding.

final class DiscoverPageProvider
    extends
        $FunctionalProvider<
          AsyncValue<BrowsePage>,
          BrowsePage,
          FutureOr<BrowsePage>
        >
    with $FutureModifier<BrowsePage>, $FutureProvider<BrowsePage> {
  /// One page of a narrowed browse grid. Autodisposing, like a search: a combination of filters
  /// is one reader's passing question rather than a shared answer worth holding.
  DiscoverPageProvider._({
    required DiscoverPageFamily super.from,
    required (MediaType, DiscoverFilters, int) super.argument,
  }) : super(
         retry: null,
         name: r'discoverPageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$discoverPageHash();

  @override
  String toString() {
    return r'discoverPageProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<BrowsePage> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<BrowsePage> create(Ref ref) {
    final argument = this.argument as (MediaType, DiscoverFilters, int);
    return discoverPage(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is DiscoverPageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$discoverPageHash() => r'77bc57af7a29731e74806cb61e03bdeeb7132e0a';

/// One page of a narrowed browse grid. Autodisposing, like a search: a combination of filters
/// is one reader's passing question rather than a shared answer worth holding.

final class DiscoverPageFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<BrowsePage>,
          (MediaType, DiscoverFilters, int)
        > {
  DiscoverPageFamily._()
    : super(
        retry: null,
        name: r'discoverPageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One page of a narrowed browse grid. Autodisposing, like a search: a combination of filters
  /// is one reader's passing question rather than a shared answer worth holding.

  DiscoverPageProvider call(
    MediaType mediaType,
    DiscoverFilters filters,
    int page,
  ) => DiscoverPageProvider._(argument: (mediaType, filters, page), from: this);

  @override
  String toString() => r'discoverPageProvider';
}
