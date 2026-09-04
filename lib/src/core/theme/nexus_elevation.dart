import 'package:flutter/painting.dart';

import 'nexus_palette.dart';

/// Elevation from `tokens/elevation.css`.
///
/// The system is deliberately flat: a card has no resting shadow, and the one shadow defined is
/// for the pressed state. Separation is carried by hairlines instead, which is why they live
/// here rather than with the colours.
abstract final class NexusElevation {
  static const List<BoxShadow> none = <BoxShadow>[];

  static const List<BoxShadow> press = <BoxShadow>[
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.16),
      offset: Offset(0, 4),
      blurRadius: 12,
    ),
  ];

  static const double hairlineWidth = 1;

  static const BorderSide hairlineLight = BorderSide(
    color: NexusPalette.hairlineLight,
    width: hairlineWidth,
  );

  static const BorderSide hairlineDark = BorderSide(
    color: NexusPalette.hairlineDark,
    width: hairlineWidth,
  );
}
