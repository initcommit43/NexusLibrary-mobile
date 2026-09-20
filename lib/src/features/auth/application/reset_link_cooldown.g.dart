// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reset_link_cooldown.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether a reset link was just asked for, so the button cannot be leaned on.
///
/// The server caps an address at five links an hour and answers 204 whether it sent one or
/// not, so a reader who keeps asking is told nothing and gets nothing back. There is no error
/// to show and no way to find out, which leaves holding the button off as the only honest
/// thing the app can do about it.
///
/// Kept alive above the screen on purpose: the screen is replaced by a notice after a send and
/// built again from nothing if the reader comes back, so a hold kept inside it would let go at
/// exactly the moment it was needed.
///
/// One timer rather than a ticking countdown. A live count would need a timer per second, and
/// the number it showed would be worth less than the sentence it sat in.

@ProviderFor(ResetLinkCooldown)
final resetLinkCooldownProvider = ResetLinkCooldownProvider._();

/// Whether a reset link was just asked for, so the button cannot be leaned on.
///
/// The server caps an address at five links an hour and answers 204 whether it sent one or
/// not, so a reader who keeps asking is told nothing and gets nothing back. There is no error
/// to show and no way to find out, which leaves holding the button off as the only honest
/// thing the app can do about it.
///
/// Kept alive above the screen on purpose: the screen is replaced by a notice after a send and
/// built again from nothing if the reader comes back, so a hold kept inside it would let go at
/// exactly the moment it was needed.
///
/// One timer rather than a ticking countdown. A live count would need a timer per second, and
/// the number it showed would be worth less than the sentence it sat in.
final class ResetLinkCooldownProvider
    extends $NotifierProvider<ResetLinkCooldown, String?> {
  /// Whether a reset link was just asked for, so the button cannot be leaned on.
  ///
  /// The server caps an address at five links an hour and answers 204 whether it sent one or
  /// not, so a reader who keeps asking is told nothing and gets nothing back. There is no error
  /// to show and no way to find out, which leaves holding the button off as the only honest
  /// thing the app can do about it.
  ///
  /// Kept alive above the screen on purpose: the screen is replaced by a notice after a send and
  /// built again from nothing if the reader comes back, so a hold kept inside it would let go at
  /// exactly the moment it was needed.
  ///
  /// One timer rather than a ticking countdown. A live count would need a timer per second, and
  /// the number it showed would be worth less than the sentence it sat in.
  ResetLinkCooldownProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'resetLinkCooldownProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$resetLinkCooldownHash();

  @$internal
  @override
  ResetLinkCooldown create() => ResetLinkCooldown();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$resetLinkCooldownHash() => r'7c6143dd797df6b301d6dcb2f0508f1b4376208b';

/// Whether a reset link was just asked for, so the button cannot be leaned on.
///
/// The server caps an address at five links an hour and answers 204 whether it sent one or
/// not, so a reader who keeps asking is told nothing and gets nothing back. There is no error
/// to show and no way to find out, which leaves holding the button off as the only honest
/// thing the app can do about it.
///
/// Kept alive above the screen on purpose: the screen is replaced by a notice after a send and
/// built again from nothing if the reader comes back, so a hold kept inside it would let go at
/// exactly the moment it was needed.
///
/// One timer rather than a ticking countdown. A live count would need a timer per second, and
/// the number it showed would be worth less than the sentence it sat in.

abstract class _$ResetLinkCooldown extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
