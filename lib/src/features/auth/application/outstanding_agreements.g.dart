// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outstanding_agreements.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The documents the signed-in reader still owes at their current version.
///
/// Told rather than asked: every session response carries the list, so this holds what the
/// last one said and never fetches. That shuts the gate before the first frame — a request
/// made after signing in would let the shell draw and then snatch it away, and since the
/// privacy policy was revised on 2026-09-20 every existing account meets this on its next
/// sign-in rather than as a rare edge case.
///
/// Holding it rather than fetching also keeps this out of the auth controller's way. Seeding
/// from inside `_adopt` while the session is still resolving would leave this waiting on the
/// very state that is waiting on it.
///
/// Empty means clear, and empty is what a signed-out reader has.

@ProviderFor(OutstandingAgreements)
final outstandingAgreementsProvider = OutstandingAgreementsProvider._();

/// The documents the signed-in reader still owes at their current version.
///
/// Told rather than asked: every session response carries the list, so this holds what the
/// last one said and never fetches. That shuts the gate before the first frame — a request
/// made after signing in would let the shell draw and then snatch it away, and since the
/// privacy policy was revised on 2026-09-20 every existing account meets this on its next
/// sign-in rather than as a rare edge case.
///
/// Holding it rather than fetching also keeps this out of the auth controller's way. Seeding
/// from inside `_adopt` while the session is still resolving would leave this waiting on the
/// very state that is waiting on it.
///
/// Empty means clear, and empty is what a signed-out reader has.
final class OutstandingAgreementsProvider
    extends $NotifierProvider<OutstandingAgreements, List<AgreementDocument>> {
  /// The documents the signed-in reader still owes at their current version.
  ///
  /// Told rather than asked: every session response carries the list, so this holds what the
  /// last one said and never fetches. That shuts the gate before the first frame — a request
  /// made after signing in would let the shell draw and then snatch it away, and since the
  /// privacy policy was revised on 2026-09-20 every existing account meets this on its next
  /// sign-in rather than as a rare edge case.
  ///
  /// Holding it rather than fetching also keeps this out of the auth controller's way. Seeding
  /// from inside `_adopt` while the session is still resolving would leave this waiting on the
  /// very state that is waiting on it.
  ///
  /// Empty means clear, and empty is what a signed-out reader has.
  OutstandingAgreementsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'outstandingAgreementsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outstandingAgreementsHash();

  @$internal
  @override
  OutstandingAgreements create() => OutstandingAgreements();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<AgreementDocument> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<AgreementDocument>>(value),
    );
  }
}

String _$outstandingAgreementsHash() =>
    r'd9fa8b3bdb5a6704fbacd66caf0dfdff6d7dd82b';

/// The documents the signed-in reader still owes at their current version.
///
/// Told rather than asked: every session response carries the list, so this holds what the
/// last one said and never fetches. That shuts the gate before the first frame — a request
/// made after signing in would let the shell draw and then snatch it away, and since the
/// privacy policy was revised on 2026-09-20 every existing account meets this on its next
/// sign-in rather than as a rare edge case.
///
/// Holding it rather than fetching also keeps this out of the auth controller's way. Seeding
/// from inside `_adopt` while the session is still resolving would leave this waiting on the
/// very state that is waiting on it.
///
/// Empty means clear, and empty is what a signed-out reader has.

abstract class _$OutstandingAgreements
    extends $Notifier<List<AgreementDocument>> {
  List<AgreementDocument> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<List<AgreementDocument>, List<AgreementDocument>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<AgreementDocument>, List<AgreementDocument>>,
              List<AgreementDocument>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
