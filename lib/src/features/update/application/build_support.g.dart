// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'build_support.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The version of the build that is actually installed, read from the bundle rather than from
/// anything compiled in by hand, so it cannot drift from what the store shows.

@ProviderFor(installedVersion)
final installedVersionProvider = InstalledVersionProvider._();

/// The version of the build that is actually installed, read from the bundle rather than from
/// anything compiled in by hand, so it cannot drift from what the store shows.

final class InstalledVersionProvider
    extends
        $FunctionalProvider<
          AsyncValue<AppVersion?>,
          AppVersion?,
          FutureOr<AppVersion?>
        >
    with $FutureModifier<AppVersion?>, $FutureProvider<AppVersion?> {
  /// The version of the build that is actually installed, read from the bundle rather than from
  /// anything compiled in by hand, so it cannot drift from what the store shows.
  InstalledVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'installedVersionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$installedVersionHash();

  @$internal
  @override
  $FutureProviderElement<AppVersion?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AppVersion?> create(Ref ref) {
    return installedVersion(ref);
  }
}

String _$installedVersionHash() => r'd001e0672e23205ce5d5c84522d0ef00635c5520';

/// Whether this build is still one the deployment will answer to.
///
/// Fails open, and deliberately: every way this check can go wrong — no signal, a refused
/// request, a version string either side cannot read — ends with the app usable. Locking
/// somebody out of their library because their train went into a tunnel would be a worse
/// failure than letting a stale build talk to the server for one more session.

@ProviderFor(buildIsSupported)
final buildIsSupportedProvider = BuildIsSupportedProvider._();

/// Whether this build is still one the deployment will answer to.
///
/// Fails open, and deliberately: every way this check can go wrong — no signal, a refused
/// request, a version string either side cannot read — ends with the app usable. Locking
/// somebody out of their library because their train went into a tunnel would be a worse
/// failure than letting a stale build talk to the server for one more session.

final class BuildIsSupportedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether this build is still one the deployment will answer to.
  ///
  /// Fails open, and deliberately: every way this check can go wrong — no signal, a refused
  /// request, a version string either side cannot read — ends with the app usable. Locking
  /// somebody out of their library because their train went into a tunnel would be a worse
  /// failure than letting a stale build talk to the server for one more session.
  BuildIsSupportedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'buildIsSupportedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$buildIsSupportedHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return buildIsSupported(ref);
  }
}

String _$buildIsSupportedHash() => r'0da8058edda3b625df32c7cfeb9797c37bb25bb9';
