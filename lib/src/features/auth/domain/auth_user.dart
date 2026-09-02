import 'package:json_annotation/json_annotation.dart';

part 'auth_user.g.dart';

/// The account a session belongs to. Mirrors `dev.nexus.auth.dto.UserResponse`.
@JsonSerializable()
class AuthUser {
  const AuthUser({required this.id, required this.email, required this.username});

  factory AuthUser.fromJson(Map<String, dynamic> json) => _$AuthUserFromJson(json);

  final int id;
  final String email;
  final String username;

  Map<String, dynamic> toJson() => _$AuthUserToJson(this);
}
