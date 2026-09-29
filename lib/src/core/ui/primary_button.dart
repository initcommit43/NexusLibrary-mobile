import 'package:flutter/material.dart';

import '../theme/nexus_colors.dart';
import '../theme/nexus_palette.dart';
import '../theme/nexus_spacing.dart';
import '../theme/nexus_type.dart';

/// The one filled action on a screen.
///
/// A pill in the brand blue rather than the platform's own accent: the accent belongs to
/// whatever the reader has set, and this is the product's colour.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.destructive = false,
    super.key,
  });

  static const double _height = 50;

  final String label;
  final VoidCallback? onPressed;

  /// Holds the button's size while it waits, so the layout does not jump on submit.
  final bool busy;

  /// For an action that cannot be taken back, which the design fills in the warning crimson.
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final enabled = onPressed != null && !busy;

    return SizedBox(
      width: double.infinity,
      height: _height,
      child: Material(
        color: !enabled
            ? colours.disabledText
            : destructive
            ? NexusPalette.warning
            : NexusPalette.primary,
        borderRadius: BorderRadius.circular(NexusRadius.full),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(NexusRadius.full),
          child: Center(
            child: busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(NexusPalette.onPrimary),
                    ),
                  )
                : Text(
                    label,
                    style: NexusType.buttonLg.copyWith(color: NexusPalette.onPrimary),
                  ),
          ),
        ),
      ),
    );
  }
}
