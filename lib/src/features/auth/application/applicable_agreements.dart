import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../domain/agreement.dart';

part 'applicable_agreements.g.dart';

/// The documents this platform is asked to accept, and where to read each one.
///
/// Public on the server and listed here rather than hardcoded: which documents apply is scoped
/// per platform there, so a native build is never offered the cookie policy and never has to
/// know that itself.
@riverpod
Future<List<AgreementDocument>> applicableAgreements(Ref ref) =>
    ref.read(agreementsApiProvider).current();
