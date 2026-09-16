import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';

/// A titled block on the detail page: 24 above, a 17pt heading, and whatever it introduces.
///
/// [inset] is false for a carousel, which runs its own left margin so its last item can be cut
/// by the screen edge; everything else sits inside the page margins.
class DetailSection extends StatelessWidget {
  const DetailSection({
    required this.title,
    required this.child,
    this.trailing,
    this.gap = NexusSpacing.sm,
    this.inset = true,
    super.key,
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final double gap;
  final bool inset;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    const margin = EdgeInsets.symmetric(horizontal: NexusSpacing.screenMargin);

    final head = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(title, style: NexusType.headingMd.copyWith(color: colours.headingText)),
        ?trailing,
      ],
    );

    return Padding(
      padding: EdgeInsets.only(
        top: NexusSpacing.lg,
        left: inset ? NexusSpacing.screenMargin : 0,
        right: inset ? NexusSpacing.screenMargin : 0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (inset) head else Padding(padding: margin, child: head),
          SizedBox(height: gap),
          child,
        ],
      ),
    );
  }
}

/// A text link. The design draws these in the primary blue rather than the darker link token,
/// so that is what is used.
class DetailLink extends StatelessWidget {
  const DetailLink({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Text(label, style: NexusType.bodySm.copyWith(color: NexusPalette.primary)),
  );
}

/// A rounded chip holding a tag or a link.
class DetailChip extends StatelessWidget {
  const DetailChip({required this.child, required this.padding, super.key});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colours.cardSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colours.hairline),
      ),
      child: child,
    );
  }
}

/// A round portrait, blank where the source has no face for the person.
class DetailPortrait extends StatelessWidget {
  const DetailPortrait({required this.size, this.image, super.key});

  final double size;
  final String? image;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: Container(
      width: size,
      height: size,
      color: NexusColors.of(context).cardSurface,
      child: image == null
          ? null
          : Image.network(
              image!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => const SizedBox.shrink(),
            ),
    ),
  );
}
