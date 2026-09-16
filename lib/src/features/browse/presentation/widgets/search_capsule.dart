import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';

/// A search field drawn as a capsule: the page's pull-down search, and the one heading a long
/// picker sheet.
class SearchCapsule extends StatelessWidget {
  const SearchCapsule({
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.focus,
    this.autofocus = false,
    this.onCleared,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final FocusNode? focus;

  /// On for the page's field, which only appears because the reader pulled for it.
  final bool autofocus;

  /// Where there is one, a clear control sits at the trailing end.
  final VoidCallback? onCleared;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.sm),
      decoration: BoxDecoration(
        color: colours.cardSurface,
        borderRadius: BorderRadius.circular(NexusRadius.full),
        border: Border.all(color: colours.hairline),
      ),
      child: Row(
        children: <Widget>[
          Icon(CupertinoIcons.search, size: 16, color: colours.metaText),
          const SizedBox(width: NexusSpacing.xs),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focus,
              autofocus: autofocus,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: NexusType.bodyMd.copyWith(color: colours.headingText),
              cursorColor: colours.link,
              decoration: InputDecoration(
                isDense: true,
                hintText: hint,
                hintStyle: NexusType.bodyMd.copyWith(color: colours.metaText),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (onCleared != null)
            GestureDetector(
              onTap: onCleared,
              behavior: HitTestBehavior.opaque,
              child: Icon(CupertinoIcons.xmark_circle_fill, size: 16, color: colours.metaText),
            ),
        ],
      ),
    );
  }
}
