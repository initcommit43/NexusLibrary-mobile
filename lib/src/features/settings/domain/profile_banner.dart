import 'package:json_annotation/json_annotation.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/domain/source.dart';

part 'profile_banner.g.dart';

/// The image at the head of the reader's profile, and the title it came from. Mirrors
/// `ProfileBannerController.BannerResponse`.
///
/// Read-only here. The banner is chosen on the web against a library the phone shows a
/// fraction of, and picking one is a browsing job rather than a settings one.
@JsonSerializable(createToJson: false)
class ProfileBanner {
  const ProfileBanner({
    required this.imageUrl,
    required this.title,
    required this.mediaType,
    required this.source,
    required this.externalId,
    this.focusX = 50,
    this.focusY = 50,
    this.zoom = 100,
  });

  factory ProfileBanner.fromJson(Map<String, dynamic> json) =>
      _$ProfileBannerFromJson(json);

  final String imageUrl;
  final String title;
  final MediaType mediaType;
  final Source source;
  final String externalId;

  /// Where in the image the interesting part is, as a percentage across and down. The web
  /// lets someone drag this; here it only says how to crop.
  @JsonKey(defaultValue: 50)
  final int focusX;

  @JsonKey(defaultValue: 50)
  final int focusY;

  /// How far in, as a percentage. 100 is the image filling the band exactly.
  @JsonKey(defaultValue: 100)
  final int zoom;
}
