import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';
import '../domain/agreement.dart';
import 'auth_controller.dart';

part 'outstanding_agreements.g.dart';

/// The documents the signed-in reader has not accepted at their current version.
///
/// Empty while nobody is signed in: the endpoint is about a particular reader and there is no
/// token to ask with. It is read again on every sign-in because that is when a version bump
/// since the last one shows up.
@Riverpod(keepAlive: true)
class OutstandingAgreements extends _$OutstandingAgreements {
  @override
  Future<List<AgreementDocument>> build() async {
    // Awaited rather than read: while the stored token is still being tried nobody is signed
    // in *yet*, and answering "none outstanding" then would be a wrong answer that the gate
    // would act on before the right one arrived.
    final reader = await ref.watch(authControllerProvider.future);
    if (reader == null) {
      return const <AgreementDocument>[];
    }
    try {
      return await ref.read(agreementsApiProvider).outstanding();
    } on ApiFailure {
      // Nothing outstanding, as far as the app is concerned. This is a prompt the client puts
      // up rather than a lock the server holds, so a read that did not land must not keep
      // someone out of their own library — and letting it throw would leave the provider
      // retrying on a backoff behind a gate they cannot see or dismiss.
      return const <AgreementDocument>[];
    }
  }

  /// Records acceptance of everything outstanding, then empties the list rather than asking
  /// again: the answer is already known and a second round trip would only delay the reader.
  Future<void> acceptAll(List<AgreementDocument> documents) async {
    await ref.read(agreementsApiProvider).accept(<AcceptedAgreement>[
      for (final document in documents) document.accepted,
    ]);
    state = const AsyncData<List<AgreementDocument>>(<AgreementDocument>[]);
  }
}
