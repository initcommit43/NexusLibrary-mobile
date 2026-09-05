import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';

/// A round control that lets the page show through it.
///
/// An approximation of the Liquid Glass buttons the design uses: iOS renders those itself and
/// Flutter draws its own widgets, so this is a blur behind a translucent fill rather than the
/// system material. Close enough to read as the same control, and worth revisiting if Flutter
/// ever exposes the real one.
class GlassButton extends StatelessWidget {
  const GlassButton({required this.icon, this.onPressed, super.key});

  static const double diameter = 48;

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return SizedBox(
      // Larger than the 44pt floor, so the visible circle is the tap target.
      width: diameter,
      height: diameter,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Material(
            color: colours.pageSurface.withValues(alpha: 0.72),
            shape: CircleBorder(side: BorderSide(color: colours.hairline)),
            child: InkWell(
              onTap: onPressed,
              customBorder: const CircleBorder(),
              child: Icon(icon, size: 22, color: colours.headingText),
            ),
          ),
        ),
      ),
    );
  }
}

/// The height the header occupies below the safe area: the button row and the gaps the design
/// puts around it.
const double glassHeaderHeight = NexusSpacing.xs + GlassButton.diameter;
