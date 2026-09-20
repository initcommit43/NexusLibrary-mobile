import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/inset_card.dart';
import '../../../routing/app_routes.dart';
import '../../home/presentation/widgets/glass_button.dart';
import '../application/content_settings.dart';
import '../domain/content_visibility.dart';
import 'widgets/settings_row.dart';

/// What the reader sees of titles their source marked 18+.
///
/// Neither switch is decided here. Whether 18+ may be turned on at all is the server's answer,
/// worked out from a date of birth the app never holds, so the switch is offered or it is not
/// and the reason comes back with it.
class MatureContentScreen extends ConsumerStatefulWidget {
  const MatureContentScreen({super.key});

  @override
  ConsumerState<MatureContentScreen> createState() => _MatureContentScreenState();
}

class _MatureContentScreenState extends ConsumerState<MatureContentScreen> {
  Object? _failure;

  Future<void> _change(Future<void> Function() apply) async {
    setState(() => _failure = null);
    try {
      await apply();
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() => _failure = failure);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final settings = ref.watch(contentSettingsProvider);
    final visibility = settings.value;

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            NexusSpacing.screenMargin,
            NexusSpacing.xs,
            NexusSpacing.screenMargin,
            NexusSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              GlassButton(
                icon: CupertinoIcons.chevron_back,
                onPressed: () => context.pop(),
              ),
              const SizedBox(height: NexusSpacing.md),
              Text(
                'Mature content',
                style: NexusType.pageTitle.copyWith(color: colours.headingText),
              ),
              const SizedBox(height: NexusSpacing.xs),
              Text(
                'Titles their source files as 18+ are hidden by default. Turning them on '
                'needs an account that is 18 or over, going by its date of birth.',
                style: NexusType.bodySm.copyWith(color: colours.metaText),
              ),
              const SizedBox(height: NexusSpacing.lg),
              if (visibility != null) ..._switches(visibility),
              if (_failure != null) ...<Widget>[
                const SizedBox(height: NexusSpacing.md),
                Text(
                  _failure is ApiFailure
                      ? (_failure! as ApiFailure).message
                      : 'Could not save that setting.',
                  style: NexusType.captionMd.copyWith(color: colours.metaText),
                ),
              ],
              const SizedBox(height: NexusSpacing.md),
              Text(
                'While 18+ titles are off they stay out of search, browse and your library. '
                'Nothing is deleted, and turning them back on brings it all back.',
                style: NexusType.bodySm.copyWith(color: colours.metaText),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _switches(ContentVisibility visibility) {
    final notifier = ref.read(contentSettingsProvider.notifier);
    final locked = visibility.lockedReason;

    return <Widget>[
      InsetCard(
        children: <Widget>[
          SettingsSwitchRow(
            label: 'Show 18+ titles',
            value: visibility.showAdult,
            onChanged: visibility.adultAllowed
                ? (on) => _change(() => notifier.showAdult(on: on))
                : null,
          ),
          SettingsSwitchRow(
            label: 'Blur their covers',
            value: visibility.blurAdult,
            onChanged: (on) => _change(() => notifier.blurAdult(on: on)),
          ),
        ],
      ),
      if (locked != null) ...<Widget>[
        const SizedBox(height: NexusSpacing.xs),
        Text(
          locked,
          style: NexusType.captionMd.copyWith(
            color: NexusColors.of(context).metaText,
          ),
        ),
      ],
      // Only while there is none. Once a date is given it can never be changed, so a row
      // leading to a form that would refuse is worse than no row at all.
      if (!visibility.dateOfBirthSet) ...<Widget>[
        const SizedBox(height: NexusSpacing.lg),
        InsetCard(
          children: <Widget>[
            SettingsRow(
              label: 'Add your date of birth',
              trailing: const SettingsChevron(),
              onPressed: () => context.pushNamed(AppRoute.dateOfBirth.name),
            ),
          ],
        ),
      ],
    ];
  }
}
