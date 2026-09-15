import 'package:flutter/material.dart';

import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';

/// The catalog to wander through, where search is for finding something already in mind.
///
/// Only the title for now: the tab is real so it keeps its own history, but what goes under
/// the title waits on its design.
class BrowseScreen extends StatelessWidget {
  const BrowseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            NexusSpacing.screenMargin,
            NexusSpacing.md,
            NexusSpacing.screenMargin,
            0,
          ),
          child: Align(
            alignment: Alignment.topLeft,
            child: Text(
              'Browse',
              style: NexusType.displayXl.copyWith(
                color: colours.headingText,
                fontWeight: FontWeight.w600,
                letterSpacing: -3,
                height: 1.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
