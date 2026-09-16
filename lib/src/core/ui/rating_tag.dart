import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

import '../theme/nexus_colors.dart';
import '../theme/nexus_palette.dart';
import '../theme/nexus_type.dart';

/// The reader's rating, a star and a score out of ten, set at caption size to sit on a
/// progress line.
class RatingTag extends StatelessWidget {
  const RatingTag({required this.rating, super.key});

  /// Nought to a hundred, as the wire carries it.
  final int rating;

  /// Out of ten with one decimal, the way the web shows it: 91 is "9.1" and 90 is "9.0", so a
  /// column of scores lines up.
  static String outOfTen(int rating) => (rating / 10).toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Icon(CupertinoIcons.star_fill, size: 11, color: NexusPalette.premiumGoldMid),
        const SizedBox(width: 3),
        Text(
          outOfTen(rating),
          style: NexusType.captionSm.copyWith(color: NexusColors.of(context).metaText),
        ),
      ],
    );
  }
}
