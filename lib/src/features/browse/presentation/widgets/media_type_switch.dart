import 'package:flutter/material.dart';

import '../../../../core/domain/media_type.dart';
import '../../../../core/ui/segmented_switch.dart';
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
  Widget build(BuildContext context) => SegmentedSwitch<MediaType>(
    segments: <MediaType, String>{for (final type in module.types) type.mediaType: type.label},
    selected: selected,
    onChanged: onChanged,
  );
}
