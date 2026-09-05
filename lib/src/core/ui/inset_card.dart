import 'package:flutter/material.dart';

import '../theme/nexus_colors.dart';
import '../theme/nexus_spacing.dart';

/// A rounded card holding rows, with a hairline between them and none at its edges.
///
/// The card's own edge is what closes the group, which is why the separators sit between rows
/// rather than under each one. They are inset from the left so the rule starts where the row's
/// content does rather than cutting the card in half.
class InsetCard extends StatelessWidget {
  const InsetCard({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colours.cardSurface,
        borderRadius: BorderRadius.circular(NexusRadius.lg),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(NexusRadius.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (var i = 0; i < children.length; i++) ...<Widget>[
              if (i > 0) _Separator(colour: colours.hairline),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator({required this.colour});

  final Color colour;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: NexusSpacing.md),
    child: Container(height: 1, color: colour),
  );
}
