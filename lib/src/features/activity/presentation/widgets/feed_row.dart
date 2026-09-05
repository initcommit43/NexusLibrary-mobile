import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';

/// One line of either feed: a cover, what it is, what happened, and when.
///
/// Shared by both tabs on purpose — a notification and an activity event are the same shape of
/// thing to read, and letting them diverge is how one screen ends up with two row designs.
class FeedRow extends StatelessWidget {
  const FeedRow({
    required this.title,
    required this.note,
    required this.when,
    this.coverUrl,
    this.unread = false,
    this.onPressed,
    super.key,
  });

  /// Tall enough for two lines of text beside a 2:3 thumbnail.
  static const double height = 76;

  /// Where the text starts, and so where a separator between rows starts too.
  static const double textInset = NexusSpacing.md + _coverWidth + NexusSpacing.sm;

  static const double _coverWidth = 44;
  static const double _coverHeight = 60;

  final String title;
  final String note;
  final String when;
  final String? coverUrl;
  final bool unread;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return InkWell(
      onTap: onPressed,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
          child: Row(
            children: <Widget>[
              _Cover(coverUrl: coverUrl),
              const SizedBox(width: NexusSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NexusType.bodyStrong.copyWith(color: colours.headingText),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NexusType.captionMd.copyWith(color: colours.metaText),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: NexusSpacing.sm),
              Text(when, style: NexusType.captionSm.copyWith(color: colours.metaText)),
              // Unread is the only thing that makes a row look new, so it is the only mark on
              // it. The gap is held whether or not the dot shows, so nothing shifts as rows
              // are read.
              const SizedBox(width: NexusSpacing.xs),
              SizedBox(
                width: 8,
                height: 8,
                child: unread
                    ? const DecoratedBox(
                        decoration: BoxDecoration(
                          color: NexusPalette.primary,
                          shape: BoxShape.circle,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({this.coverUrl});

  final String? coverUrl;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final radius = BorderRadius.circular(NexusRadius.md);

    return SizedBox(
      width: FeedRow._coverWidth,
      height: FeedRow._coverHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colours.pageSurface,
          borderRadius: radius,
          border: Border.all(color: colours.hairline),
        ),
        // A run happened to an import rather than to a title, so it has no cover at all. The
        // slot is kept rather than closed up: rows of two heights in one card read as a fault.
        child: coverUrl == null
            ? null
            : ClipRRect(
                borderRadius: radius,
                child: Image.network(
                  coverUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => const SizedBox.shrink(),
                ),
              ),
      ),
    );
  }
}
