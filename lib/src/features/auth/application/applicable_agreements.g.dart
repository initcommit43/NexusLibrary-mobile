// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'applicable_agreements.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The documents this platform is asked to accept, and where to read each one.
///
/// Public on the server and listed here rather than hardcoded: which documents apply is scoped
/// per platform there, so a native build is never offered the cookie policy and never has to
/// know that itself.

@ProviderFor(applicableAgreements)
final applicableAgreementsProvider = ApplicableAgreementsProvider._();

/// The documents this platform is asked to accept, and where to read each one.
///
/// Public on the server and listed here rather than hardcoded: which documents apply is scoped
/// per platform there, so a native build is never offered the cookie policy and never has to
/// know that itself.

final class ApplicableAgreementsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AgreementDocument>>,
          List<AgreementDocument>,
          FutureOr<List<AgreementDocument>>
        >
    with
        $FutureModifier<List<AgreementDocument>>,
        $FutureProvider<List<AgreementDocument>> {
  /// The documents this platform is asked to accept, and where to read each one.
  ///
  /// Public on the server and listed here rather than hardcoded: which documents apply is scoped
  /// per platform there, so a native build is never offered the cookie policy and never has to
  /// know that itself.
  ApplicableAgreementsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'applicableAgreementsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$applicableAgreementsHash();

  @$internal
  @override
  $FutureProviderElement<List<AgreementDocument>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AgreementDocument>> create(Ref ref) {
    return applicableAgreements(ref);
  }
}

String _$applicableAgreementsHash() =>
    r'621ac2fad6d54043912c9f42d50400f02b25f77d';
