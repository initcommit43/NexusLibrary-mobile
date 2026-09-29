import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/media_type.dart';
import '../../home/domain/nexus_module.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_palette.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/inset_card.dart';
import '../../../core/ui/primary_button.dart';
import '../../home/presentation/widgets/glass_button.dart';
import '../application/account_controller.dart';
import 'widgets/clear_library_dialog.dart';
import 'widgets/settings_row.dart';

/// Deletes the entries on the shelves the reader chooses, and nothing else.
///
/// Narrower than deleting the account, and said so plainly: the account, the connected
/// services and the settings are untouched. Every shelf starts ticked, because someone who
/// came here usually means all of them — but the tick is still theirs to see before it runs.
class ClearLibraryScreen extends ConsumerStatefulWidget {
  const ClearLibraryScreen({super.key});

  @override
  ConsumerState<ClearLibraryScreen> createState() => _ClearLibraryScreenState();
}

class _ClearLibraryScreenState extends ConsumerState<ClearLibraryScreen> {
  static List<ModuleMediaType> get _media =>
      <ModuleMediaType>[for (final module in nexusModules) ...module.types];

  late final Set<MediaType> _chosen = <MediaType>{
    for (final type in _media) type.mediaType,
  };

  bool _clearing = false;
  Object? _failure;
  String? _done;

  Future<void> _clear() async {
    final chosen = <MediaType>[
      for (final type in _media)
        if (_chosen.contains(type.mediaType)) type.mediaType,
    ];
    if (chosen.isEmpty) {
      return;
    }

    final names = <String>[
      for (final type in _media)
        if (_chosen.contains(type.mediaType)) type.label,
    ];
    // Asked here rather than trusted to the button: this is the one control on the screen
    // and nothing it removes can be put back.
    final confirmed = await ClearLibraryDialog.show(context, shelves: names);
    if (!confirmed || !mounted) {
      return;
    }

    setState(() {
      _clearing = true;
      _failure = null;
      _done = null;
    });
    try {
      final cleared = await ref.read(accountControllerProvider.notifier).clearLibrary(chosen);
      if (mounted) {
        setState(() {
          _done = cleared.entries == 0
              ? 'Nothing to clear on those shelves.'
              : 'Cleared ${cleared.entries} ${cleared.entries == 1 ? 'entry' : 'entries'}.';
        });
      }
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() => _failure = failure);
      }
    } finally {
      if (mounted) {
        setState(() => _clearing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final note = _failure is ApiFailure ? (_failure! as ApiFailure).message : _done;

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
                'Clear your library',
                style: NexusType.pageTitle.copyWith(color: colours.headingText),
              ),
              const SizedBox(height: NexusSpacing.xs),
              Text(
                'This permanently deletes the entries on the shelves you choose.',
                style: NexusType.bodySm.copyWith(
                  color: NexusPalette.warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: NexusSpacing.xxs),
              Text(
                'Their ratings, progress, notes, reviews and the activity recorded against '
                'them go with them. Your account, your connected services and your settings '
                'are untouched. Nothing is archived and nothing can be recovered.',
                style: NexusType.bodySm.copyWith(color: colours.metaText),
              ),
              const SizedBox(height: NexusSpacing.lg),
              Padding(
                padding: const EdgeInsets.only(left: NexusSpacing.md),
                child: Text(
                  'Which shelves',
                  style: NexusType.captionMd.copyWith(color: colours.metaText),
                ),
              ),
              const SizedBox(height: NexusSpacing.xs),
              InsetCard(
                children: <Widget>[
                  for (final type in _media)
                    SettingsRow(
                      label: type.label,
                      onPressed: () => setState(() {
                        if (!_chosen.remove(type.mediaType)) {
                          _chosen.add(type.mediaType);
                        }
                      }),
                      trailing: _chosen.contains(type.mediaType)
                          ? const Icon(
                              CupertinoIcons.checkmark,
                              size: 17,
                              color: NexusPalette.primary,
                              semanticLabel: 'Chosen',
                            )
                          : const SizedBox(width: 17),
                    ),
                ],
              ),
              if (note != null) ...<Widget>[
                const SizedBox(height: NexusSpacing.md),
                Text(
                  note,
                  style: NexusType.captionMd.copyWith(color: colours.metaText),
                ),
              ],
              const SizedBox(height: NexusSpacing.lg),
              PrimaryButton(
                label: 'Clear these shelves',
                busy: _clearing,
                destructive: true,
                onPressed: _chosen.isEmpty ? null : _clear,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
