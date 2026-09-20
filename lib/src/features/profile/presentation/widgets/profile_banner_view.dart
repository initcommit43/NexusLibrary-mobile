import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../settings/domain/profile_banner.dart';

/// The band at the head of the profile: the image chosen on the web, cropped the way it was
/// framed there.
///
/// Full-bleed, so it runs under the screen margin the rest of the page keeps. A reader who
/// never chose one gets the accent, which reads as a deliberate band rather than a hole.
///
/// The band is not editable here — banners are picked in the browser — so tapping it says so
/// instead of doing nothing, which is the only cue a reader gets that the choice exists.
class ProfileBannerView extends StatefulWidget {
  const ProfileBannerView({required this.banner, super.key});

  static const double height = 160;

  final ProfileBanner? banner;

  @override
  State<ProfileBannerView> createState() => _ProfileBannerViewState();
}

class _ProfileBannerViewState extends State<ProfileBannerView> {
  static const Duration _linger = Duration(seconds: 3);
  static const Duration _fade = Duration(milliseconds: 340);

  Timer? _dismiss;
  bool _hinting = false;

  @override
  void dispose() {
    _dismiss?.cancel();
    super.dispose();
  }

  /// Each tap restarts the countdown, so tapping again holds the hint rather than cutting the
  /// previous one short.
  void _hint() {
    _dismiss?.cancel();
    setState(() => _hinting = true);
    _dismiss = Timer(_linger, () {
      if (mounted) setState(() => _hinting = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final chosen = widget.banner;

    return SizedBox(
      height: ProfileBannerView.height,
      width: double.infinity,
      child: GestureDetector(
        onTap: _hint,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          // The accent sits under the image rather than opposite it in a conditional, so a
          // banner that fails to load lands on the same band as a reader who has none.
          decoration: const BoxDecoration(color: NexusPalette.primary),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              if (chosen != null)
                Image.network(
                  chosen.imageUrl,
                  fit: BoxFit.cover,
                  // The web stores the framing as a percentage across and down; an alignment
                  // runs -1 to 1 over the same span.
                  alignment: Alignment(
                    chosen.focusX / 50 - 1,
                    chosen.focusY / 50 - 1,
                  ),
                  scale: chosen.zoom <= 0 ? 1 : 100 / chosen.zoom,
                  errorBuilder: (context, error, stack) => const SizedBox.shrink(),
                ),
              Center(
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _hinting ? 1 : 0,
                    duration: _fade,
                    child: const _BannerHint(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The same blur-behind-a-translucent-fill as the glass buttons, shaped as a pill, so the hint
/// stays legible over the accent and over any image a reader has chosen.
class _BannerHint extends StatelessWidget {
  const _BannerHint();

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(NexusRadius.full),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colours.pageSurface.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(NexusRadius.full),
            border: Border.all(color: colours.hairline),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: NexusSpacing.md,
              vertical: NexusSpacing.xs,
            ),
            child: Text(
              'Choose a banner on the web',
              style: NexusType.captionMd.copyWith(color: colours.headingText),
            ),
          ),
        ),
      ),
    );
  }
}
