import 'package:json_annotation/json_annotation.dart';

part 'content_visibility.g.dart';

/// What the reader may see of titles their source marked 18+. Mirrors
/// `dev.nexus.core.content.ContentPreferences.Visibility`.
///
/// [adultAllowed] is the server's answer, not the app's: it is worked out from a date of birth
/// the client never holds. Nothing here is decided locally — the switch is offered or it is
/// not, and the reason comes from [dateOfBirthSet].
@JsonSerializable(createToJson: false)
class ContentVisibility {
  const ContentVisibility({
    required this.showAdult,
    required this.blurAdult,
    required this.adultAllowed,
    required this.dateOfBirthSet,
  });

  factory ContentVisibility.fromJson(Map<String, dynamic> json) =>
      _$ContentVisibilityFromJson(json);

  final bool showAdult;
  final bool blurAdult;

  /// Whether the account is old enough to turn 18+ titles on at all.
  final bool adultAllowed;

  /// Whether a date of birth has ever been given. An account made before registration asked
  /// for one has none, and cannot be judged old enough until it does.
  final bool dateOfBirthSet;

  /// Why the 18+ switch cannot be touched, or null when it can.
  String? get lockedReason {
    if (adultAllowed) return null;
    return dateOfBirthSet ? '18 and over only' : 'Add your date of birth first';
  }
}
