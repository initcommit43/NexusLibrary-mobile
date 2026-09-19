import 'package:json_annotation/json_annotation.dart';

part 'auth_user.g.dart';

/// The account a session belongs to. Mirrors `dev.nexus.auth.dto.UserResponse`.
@JsonSerializable()
class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.username,
    this.createdAt,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => _$AuthUserFromJson(json);

  final int id;
  final String email;
  final String username;

  /// When the account was opened — "member since" on the profile. Nullable because an
  /// installed build outlives the deployment it was written against, and a phone still
  /// talking to a server from before this field existed must parse the answer, not fail on it.
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$AuthUserToJson(this);
}
