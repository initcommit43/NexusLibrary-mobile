import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/inset_card.dart';
import '../../library/application/library_controller.dart';
import '../../library/domain/tracked_item.dart';
import '../application/current_module.dart';
import '../domain/nexus_module.dart';
import 'widgets/glass_button.dart';

/// The screen behind home, where the reader moves between modules.
///
/// Reached from home's back control, and left the same way — picking a module or going back
/// both land on home, which is why there is nothing else on it.
class ModulePickerScreen extends ConsumerWidget {
  const ModulePickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colours = NexusColors.of(context);
    final current = ref.watch(currentModuleProvider).value;
    final library = ref.watch(libraryProvider).value;

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // The same header rhythm home uses: 8 below the status bar, then 16 under the
              // control row.
              const SizedBox(height: NexusSpacing.xs),
              GlassButton(
                icon: CupertinoIcons.chevron_back,
                onPressed: () => context.pop(),
              ),
              const SizedBox(height: NexusSpacing.md),
              Text(
                'NexusLibrary',
                style: NexusType.displayXl.copyWith(
                  color: colours.headingText,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -3,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: NexusSpacing.xs),
              Text(
                'Pick up where you left off',
                style: NexusType.bodySm.copyWith(color: colours.metaText),
              ),
              const SizedBox(height: NexusSpacing.xl),
              InsetCard(
                children: <Widget>[
                  for (final module in nexusModules)
                    _ModuleRow(
                      module: module,
                      current: module.slug == current?.slug,
                      tracked: library == null ? null : _countIn(module, library),
                      onPressed: () async {
                        await ref.read(currentModuleProvider.notifier).choose(module);
                        if (context.mounted) context.pop();
                      },
                    ),
                ],
              ),
              const SizedBox(height: NexusSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  static int _countIn(NexusModule module, List<TrackedItem> library) {
    final types = module.types.map((t) => t.mediaType).toSet();
    return library.where((entry) => types.contains(entry.mediaType)).length;
  }
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({
    required this.module,
    required this.current,
    required this.tracked,
    required this.onPressed,
  });

  final NexusModule module;
  final bool current;

  /// How many titles the module holds, or null while the library is still loading.
  final int? tracked;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    // The module you are in is named in the brand colour rather than given a badge, which
    // would make its row a different shape from the others.
    final accent = current ? colours.link : null;

    return InkWell(
      onTap: onPressed,
      child: SizedBox(
        height: 64,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      module.label,
                      style: NexusType.headingMd.copyWith(
                        color: accent ?? colours.headingText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      current ? 'Current' : _tracked,
                      style: NexusType.captionMd.copyWith(
                        color: accent ?? colours.metaText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(CupertinoIcons.chevron_forward, size: 14, color: colours.metaText),
            ],
          ),
        ),
      ),
    );
  }

  String get _tracked => tracked == null ? ' ' : '$tracked tracked';
}
