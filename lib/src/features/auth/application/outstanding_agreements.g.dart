// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outstanding_agreements.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The documents the signed-in reader has not accepted at their current version.
///
/// Empty while nobody is signed in: the endpoint is about a particular reader and there is no
/// token to ask with. It is read again on every sign-in because that is when a version bump
/// since the last one shows up.

@ProviderFor(OutstandingAgreements)
final outstandingAgreementsProvider = OutstandingAgreementsProvider._();

/// The documents the signed-in reader has not accepted at their current version.
///
/// Empty while nobody is signed in: the endpoint is about a particular reader and there is no
/// token to ask with. It is read again on every sign-in because that is when a version bump
/// since the last one shows up.
final class OutstandingAgreementsProvider
    extends
        $AsyncNotifierProvider<OutstandingAgreements, List<AgreementDocument>> {
  /// The documents the signed-in reader has not accepted at their current version.
  ///
  /// Empty while nobody is signed in: the endpoint is about a particular reader and there is no
  /// token to ask with. It is read again on every sign-in because that is when a version bump
  /// since the last one shows up.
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
}

String _$outstandingAgreementsHash() =>
    r'21729ae598f27cd9bf5dcb71ffeb08581d3aa6f0';

/// The documents the signed-in reader has not accepted at their current version.
///
/// Empty while nobody is signed in: the endpoint is about a particular reader and there is no
/// token to ask with. It is read again on every sign-in because that is when a version bump
/// since the last one shows up.

abstract class _$OutstandingAgreements
    extends $AsyncNotifier<List<AgreementDocument>> {
  FutureOr<List<AgreementDocument>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<List<AgreementDocument>>,
              List<AgreementDocument>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<AgreementDocument>>,
                List<AgreementDocument>
              >,
              AsyncValue<List<AgreementDocument>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
