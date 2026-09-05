import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_palette.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/inset_card.dart';
import '../../../core/ui/nexus_tab_bar.dart';
import '../../../routing/app_routes.dart';
import '../../auth/application/auth_controller.dart';

/// Who the reader is, and the way into settings.
///
/// Deliberately short of the design: the activity map and the favourites row are still being
/// worked on, so only the parts that are settled are here. What is drawn is the whole of what
/// v1 settings holds — no speculative rows.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colours = NexusColors.of(context);
    final reader = ref.watch(authControllerProvider).value;

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            NexusSpacing.screenMargin,
            NexusSpacing.md,
            NexusSpacing.screenMargin,
            NexusTabBar.reservedHeight,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Profile',
                style: NexusType.displayXl.copyWith(
                  color: colours.headingText,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -3,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: NexusSpacing.lg),
              _Identity(username: reader?.username, email: reader?.email),
              const SizedBox(height: NexusSpacing.lg),
              InsetCard(
                children: <Widget>[
                  // One row rather than four. The four were standing in for a settings page
                  // that did not exist; now that it does, they are its sections.
                  _Setting(
                    label: 'Settings',
                    onPressed: () => context.pushNamed(AppRoute.settings.name),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({this.username, this.email});

  final String? username;
  final String? email;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Row(
      children: <Widget>[
        // A person rather than an initial: a letter in a circle is a stand-in for a photo,
        // not a picture of anybody.
        Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: NexusPalette.primary,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            CupertinoIcons.person_fill,
            size: 30,
            color: NexusPalette.onPrimary,
          ),
        ),
        const SizedBox(width: NexusSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                username ?? '',
                style: NexusType.headingXl.copyWith(
                  color: colours.headingText,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                email ?? '',
                style: NexusType.captionMd.copyWith(color: colours.metaText),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Setting extends StatelessWidget {
  const _Setting({required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return InkWell(
      onTap: onPressed,
      child: SizedBox(
        height: 52,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                label,
                style: NexusType.bodyMd.copyWith(color: colours.headingText),
              ),
              Icon(CupertinoIcons.chevron_forward, size: 14, color: colours.metaText),
            ],
          ),
        ),
      ),
    );
  }
}
