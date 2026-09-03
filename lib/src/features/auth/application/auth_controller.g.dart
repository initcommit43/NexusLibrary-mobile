// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Who is signed in, or null for nobody.
///
/// The access token is not part of this state: it lives in the interceptor, which is the only
/// thing that needs it, and keeping it out of the widget tree keeps it out of anything that
/// dumps state for diagnostics.

@ProviderFor(AuthController)
final authControllerProvider = AuthControllerProvider._();

/// Who is signed in, or null for nobody.
///
/// The access token is not part of this state: it lives in the interceptor, which is the only
/// thing that needs it, and keeping it out of the widget tree keeps it out of anything that
/// dumps state for diagnostics.
final class AuthControllerProvider
    extends $AsyncNotifierProvider<AuthController, AuthUser?> {
  /// Who is signed in, or null for nobody.
  ///
  /// The access token is not part of this state: it lives in the interceptor, which is the only
  /// thing that needs it, and keeping it out of the widget tree keeps it out of anything that
  /// dumps state for diagnostics.
  AuthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authControllerHash();

  @$internal
  @override
  AuthController create() => AuthController();
}

String _$authControllerHash() => r'795f75f2ca0e7d0a489fcb1ad3eb26ea2c15871d';

/// Who is signed in, or null for nobody.
///
/// The access token is not part of this state: it lives in the interceptor, which is the only
/// thing that needs it, and keeping it out of the widget tree keeps it out of anything that
/// dumps state for diagnostics.

abstract class _$AuthController extends $AsyncNotifier<AuthUser?> {
  FutureOr<AuthUser?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AuthUser?>, AuthUser?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AuthUser?>, AuthUser?>,
              AsyncValue<AuthUser?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
