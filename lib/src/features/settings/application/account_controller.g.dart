// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the reader can do to their own account.
///
/// Holds no state: the account itself lives in the auth controller, which is the only thing
/// that may say who is signed in. Failures are thrown rather than stored, because the screen
/// that started one is the only thing that knows where to say so.

@ProviderFor(AccountController)
final accountControllerProvider = AccountControllerProvider._();

/// What the reader can do to their own account.
///
/// Holds no state: the account itself lives in the auth controller, which is the only thing
/// that may say who is signed in. Failures are thrown rather than stored, because the screen
/// that started one is the only thing that knows where to say so.
final class AccountControllerProvider
    extends $NotifierProvider<AccountController, void> {
  /// What the reader can do to their own account.
  ///
  /// Holds no state: the account itself lives in the auth controller, which is the only thing
  /// that may say who is signed in. Failures are thrown rather than stored, because the screen
  /// that started one is the only thing that knows where to say so.
  AccountControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountControllerHash();

  @$internal
  @override
  AccountController create() => AccountController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$accountControllerHash() => r'4118637902378b1dac2e9f1b62f14299b57250d0';

/// What the reader can do to their own account.
///
/// Holds no state: the account itself lives in the auth controller, which is the only thing
/// that may say who is signed in. Failures are thrown rather than stored, because the screen
/// that started one is the only thing that knows where to say so.

abstract class _$AccountController extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
