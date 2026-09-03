import 'package:json_annotation/json_annotation.dart';

part 'profile_update.g.dart';

/// A change to the reader's own email or username. Mirrors
/// `dev.nexus.core.account.AccountRequests.ProfileUpdate`.
///
/// Both fields are optional and an omitted one is left alone; the server takes no id, so this
/// can only ever edit the account the token belongs to.
@JsonSerializable(createFactory: false, includeIfNull: false)
class ProfileUpdate {
  const ProfileUpdate({this.email, this.username});

  final String? email;

  /// Letters, numbers, underscores and hyphens, three to thirty-two of them. The server says
  /// so too, and its message is the one worth showing.
  final String? username;

  Map<String, dynamic> toJson() => _$ProfileUpdateToJson(this);
}
