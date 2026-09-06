import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../settings/domain/profile_banner.dart';

/// The band at the head of the profile: the image chosen on the web, cropped the way it was
/// framed there.
///
/// Full-bleed, so it runs under the screen margin the rest of the page keeps. A reader who
/// never chose one gets the plain surface, which is a bare head rather than a hole.
class ProfileBannerView extends StatelessWidget {
  const ProfileBannerView({required this.banner, super.key});

  static const double height = 160;

  final ProfileBanner? banner;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final chosen = banner;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(color: colours.elevatedSurface),
        child: chosen == null
            ? null
            : Image.network(
                chosen.imageUrl,
                fit: BoxFit.cover,
                // The web stores the framing as a percentage across and down; an alignment
                // runs -1 to 1 over the same span.
                alignment: Alignment(
                  chosen.focusX / 50 - 1,
                  chosen.focusY / 50 - 1,
                ),
                scale: chosen.zoom <= 0 ? 1 : 100 / chosen.zoom,
                // A banner that will not load leaves the surface behind it, which is the same
                // thing a reader without one sees.
                errorBuilder: (context, error, stack) => const SizedBox.shrink(),
              ),
      ),
    );
  }
}
