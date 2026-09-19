import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_palette.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/nexus_tab_bar.dart';
import '../../../core/ui/poster_card.dart';
import '../../../core/ui/primary_button.dart';
import '../../../routing/app_routes.dart';
import '../../auth/application/auth_controller.dart';
import '../../library/domain/tracked_item.dart';
import '../application/profile_sections.dart';
import 'widgets/activity_map.dart';
import 'widgets/profile_banner_view.dart';

/// Who the reader is, what they have been doing, and the way into settings.
///
/// Every section here is the one the design draws, but two of them are further along on the
/// web: the favourites row cannot be rearranged from the phone, and the banner is chosen
/// there rather than here.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const double _avatar = 64;

  /// How far the avatar hangs below the banner: half of it, so it sits on the edge.
  static const double _overlap = _avatar / 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colours = NexusColors.of(context);
    final reader = ref.watch(authControllerProvider).value;
    final banner = ref.watch(profileBannerProvider).value;
    final history = ref.watch(activityHistoryProvider).value ?? const [];
    final favourites = ref.watch(favouriteEntriesProvider);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // No SafeArea above this: the banner runs under the status bar, which is the
            // whole point of a full-bleed image at the head of a page.
            SizedBox(
              height: ProfileBannerView.height + _overlap,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: ProfileBannerView(banner: banner),
                  ),
                  Positioned(
                    top: ProfileBannerView.height - _overlap,
                    left: NexusSpacing.screenMargin,
                    right: NexusSpacing.screenMargin,
                    child: _Identity(
                      username: reader?.username,
                      memberSince: reader?.createdAt,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                NexusSpacing.screenMargin,
                NexusSpacing.lg,
                NexusSpacing.screenMargin,
                NexusTabBar.reservedHeight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  PrimaryButton(
                    label: 'Settings',
                    onPressed: () => context.pushNamed(AppRoute.settings.name),
                  ),
                  const SizedBox(height: NexusSpacing.lg),
                  _Section(
                    label: 'Activity',
                    centred: true,
                    child: ActivityMap(days: history, weeks: profileHistoryWeeks),
                  ),
                  const SizedBox(height: NexusSpacing.lg),
                  _Favourites(entries: favourites),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({this.username, this.memberSince});

  final String? username;

  /// When the account was opened, or null from a deployment that predates the field.
  final DateTime? memberSince;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Row(
      children: <Widget>[
        // A person rather than an initial: a letter in a circle is a stand-in for a photo,
        // not a picture of anybody. Ringed in the page colour so it reads as sitting on the
        // banner rather than being cut out of it.
        Container(
          width: ProfileScreen._avatar,
          height: ProfileScreen._avatar,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: NexusPalette.primary,
            shape: BoxShape.circle,
            border: Border.all(color: colours.pageSurface, width: 3),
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
              // Nothing at all rather than a blank line when the date is missing: an empty
              // caption would still take its height and leave the name floating off centre.
              if (memberSince case final DateTime joined) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  'Member since ${_monthAndYear(joined)}',
                  style: NexusType.captionMd.copyWith(color: colours.metaText),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

const List<String> _monthNames = <String>[
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// "March 2024". By hand, like the other dates in the app: no formatting package is bundled,
/// and the server sends an instant, which is read in the reader's own zone so an account
/// opened late on the last of the month is not backdated to the one before.
String _monthAndYear(DateTime moment) {
  final local = moment.toLocal();
  return '${_monthNames[local.month - 1]} ${local.year}';
}

/// A titled block: a small heading, then whatever it introduces.
class _Section extends StatelessWidget {
  const _Section({
    required this.label,
    required this.child,
    this.centred = false,
    this.trailing,
  });

  final String label;
  final Widget child;

  /// The map is titled over its middle rather than from the left, because the squares are
  /// centred under it and a heading hard left would not line up with anything.
  final bool centred;

  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final heading = Text(
      label,
      style: NexusType.headingMd.copyWith(
        color: colours.headingText,
        fontWeight: FontWeight.w600,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (centred)
          Center(child: heading)
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[heading, ?trailing],
          ),
        const SizedBox(height: NexusSpacing.sm),
        child,
      ],
    );
  }
}

class _Favourites extends StatelessWidget {
  const _Favourites({required this.entries});

  /// The design draws these at 100 x 143, which is the cover shape the rest of the app uses.
  static const double _width = 100;
  static const double _height = 143;

  final List<TrackedItem> entries;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return _Section(
      label: 'Favourites',
      // Drawn but not wired, the way a card carries its status menu: rearranging is a screen
      // of its own and it is not built.
      trailing: Text(
        'Edit',
        style: NexusType.captionMd.copyWith(color: colours.metaText),
      ),
      child: SizedBox(
        height: _height,
        child: entries.isEmpty
            ? Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Nothing marked yet.',
                  style: NexusType.bodySm.copyWith(color: colours.metaText),
                ),
              )
            : ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: entries.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: NexusSpacing.sm),
                itemBuilder: (context, index) => PosterCover(
                  coverUrl: entries[index].coverUrl,
                  width: _width,
                  height: _height,
                  showStatusMenu: false,
                ),
              ),
      ),
    );
  }
}
