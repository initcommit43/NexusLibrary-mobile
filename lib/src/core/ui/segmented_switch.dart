import 'package:flutter/cupertino.dart' show CupertinoSlidingSegmentedControl;
import 'package:flutter/material.dart';

import '../theme/nexus_colors.dart';
import '../theme/nexus_spacing.dart';
import '../theme/nexus_type.dart';

/// A full-width choice between a few labelled options: Anime or Manga, Notifications or
/// Activity.
///
/// The track and thumb are left to Cupertino's defaults, which are the iOS segmented control
/// the design draws in both modes. Both labels stay in the heading colour, as iOS draws them;
/// only the weight marks the chosen one.
class SegmentedSwitch<T extends Object> extends StatelessWidget {
  const SegmentedSwitch({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final Map<T, String> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return SizedBox(
      width: double.infinity,
      child: CupertinoSlidingSegmentedControl<T>(
        groupValue: selected,
        onValueChanged: (value) {
          if (value != null) onChanged(value);
        },
        children: <T, Widget>{
          for (final MapEntry(key: value, value: label) in segments.entries)
            value: Padding(
              // Brings the control to the 32 points iOS draws it at.
              padding: const EdgeInsets.symmetric(vertical: NexusSpacing.xxs),
              child: Text(
                label,
                style: NexusType.captionMd.copyWith(
                  color: colours.headingText,
                  fontWeight: value == selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
        },
      ),
    );
  }
}
