import 'package:json_annotation/json_annotation.dart';

import 'agreement.dart';
import 'auth_user.dart';

part 'auth_session.g.dart';

/// A live session as the server hands it to a native client.
///
/// [refreshToken] is non-nullable here even though the wire format allows it to be absent: a
/// response without one is a browser session, which this client can do nothing with, so it is
/// rejected at the edge rather than carried inward as a null.
@JsonSerializable(explicitToJson: true)
class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    this.outstandingAgreements = const <AgreementDocument>[],
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) => _$AuthSessionFromJson(json);

  final String accessToken;
  final String refreshToken;
  final AuthUser user;

  /// What this reader still owes, sent with the session rather than asked for afterwards.
  ///
  /// It arrives here so the gate can be shut before the first frame: a separate request would
  /// let the app shell appear and then be snatched away, and since the privacy policy was
  /// revised on 2026-09-20 every existing account hits this on its next sign-in.
  // Read from the wire but never written back: a session is persisted as its tokens, and
  // what was outstanding at sign-in is answered again by the server next time.
  @JsonKey(defaultValue: <AgreementDocument>[], includeToJson: false)
  final List<AgreementDocument> outstandingAgreements;

  Map<String, dynamic> toJson() => _$AuthSessionToJson(this);
}
