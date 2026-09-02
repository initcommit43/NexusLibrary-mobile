import 'package:json_annotation/json_annotation.dart';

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
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) => _$AuthSessionFromJson(json);

  final String accessToken;
  final String refreshToken;
  final AuthUser user;

  Map<String, dynamic> toJson() => _$AuthSessionToJson(this);
}
