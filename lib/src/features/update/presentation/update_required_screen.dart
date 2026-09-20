import 'package:flutter/material.dart';

import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';

/// Shown in place of everything else when the deployment has stopped answering to this build.
///
/// There is no way out of it and no control on it. Where a person goes to update depends on
/// how the app was distributed, and that is not settled — a button that cannot lead anywhere
/// would be worse than the sentence alone, which at least says what to do.
class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.screenMargin),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Update required',
                style: NexusType.pageTitle.copyWith(color: colours.headingText),
              ),
              const SizedBox(height: NexusSpacing.xs),
              Text(
                'This version of NexusLibrary is too old for the server to answer. Update to '
                'the latest version to carry on.',
                style: NexusType.bodySm.copyWith(color: colours.metaText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
