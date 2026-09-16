import 'package:flutter/cupertino.dart' show CupertinoSlidingSegmentedControl;
import 'package:flutter/material.dart';

import '../../../../core/domain/media_type.dart';
import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../home/domain/nexus_module.dart';

/// Which of a module's media types the page is showing: Anime or Manga, Films or Shows.
class MediaTypeSwitch extends StatelessWidget {
  const MediaTypeSwitch({
    required this.module,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final NexusModule module;
  final MediaType selected;
  final ValueChanged<MediaType> onChanged;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return SizedBox(
      width: double.infinity,
      child: CupertinoSlidingSegmentedControl<MediaType>(
        groupValue: selected,
        backgroundColor: colours.elevatedSurface,
        thumbColor: colours.cardSurface,
        onValueChanged: (value) {
          if (value != null) onChanged(value);
        },
        children: <MediaType, Widget>{
          for (final type in module.types)
            type.mediaType: Padding(
              padding: const EdgeInsets.symmetric(vertical: NexusSpacing.xs),
              child: Text(
                type.label,
                style: NexusType.captionMd.copyWith(
                  color: type.mediaType == selected ? colours.headingText : colours.metaText,
                  fontWeight: type.mediaType == selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
        },
      ),
    );
  }
}
