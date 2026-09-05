import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../../core/ui/poster_card.dart';
import '../../domain/home_shelf.dart';

/// One row: its heading, and the covers under it.
///
/// The covers scroll sideways and are allowed to run off the right edge. A row that stopped
/// short of the edge would look finished when it is not — the bleed is what says there is
/// more.
class ShelfCarousel extends StatelessWidget {
  const ShelfCarousel({required this.shelf, this.onSeeAll, super.key});

  final HomeShelf shelf;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.screenMargin),
          child: _SectionHead(label: shelf.label, onSeeAll: onSeeAll),
        ),
        const SizedBox(height: NexusSpacing.sm),
        SizedBox(
          height: _carouselHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            // No right inset: the last card is meant to be cut by the edge.
            padding: const EdgeInsets.only(left: NexusSpacing.screenMargin),
            itemCount: shelf.posters.length,
            separatorBuilder: (context, index) => const SizedBox(width: NexusSpacing.sm),
            itemBuilder: (context, index) {
              final poster = shelf.posters[index];
              return PosterCard(
                title: poster.title,
                caption: poster.caption,
                coverUrl: poster.coverUrl,
              );
            },
          ),
        ),
      ],
    );
  }

  /// Cover, then the two text lines the card reserves, with their gaps.
  static final double _carouselHeight = PosterCard.heightFor(PosterCard.defaultWidth);
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.label, this.onSeeAll});

  final String label;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Flexible(
          child: Text(
            label,
            style: NexusType.headingMd.copyWith(color: colours.headingText),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (onSeeAll != null)
          GestureDetector(
            onTap: onSeeAll,
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text('See all', style: NexusType.buttonMd.copyWith(color: colours.link)),
                const SizedBox(width: 2),
                Icon(CupertinoIcons.chevron_forward, size: 14, color: colours.link),
              ],
            ),
          ),
      ],
    );
  }
}
