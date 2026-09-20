import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../domain/agreement.dart';

part 'outstanding_agreements.g.dart';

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
@Riverpod(keepAlive: true)
class OutstandingAgreements extends _$OutstandingAgreements {
  @override
  List<AgreementDocument> build() => const <AgreementDocument>[];

  /// What a session response said. Also what signing out puts back to nothing.
  void seed(List<AgreementDocument> documents) => state = documents;

  /// Records acceptance, then empties the list rather than asking again.
  ///
  /// The versions sent are the ones that arrived with the documents: a stale version is
  /// refused outright rather than corrected, so guessing one would fail the whole call.
  Future<void> acceptAll(List<AgreementDocument> documents) async {
    await ref.read(agreementsApiProvider).accept(<AcceptedAgreement>[
      for (final document in documents) document.accepted,
    ]);
    state = const <AgreementDocument>[];
  }
}
