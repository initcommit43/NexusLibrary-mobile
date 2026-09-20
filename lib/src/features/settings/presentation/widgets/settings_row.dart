import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';

/// One row in a settings card: a label on the left, and whatever the row is for on the right.
///
/// Fixed at 52 high rather than sized to its contents. The rows in a card are siblings and a
/// taller one among them reads as a fault rather than as emphasis.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    required this.label,
    this.trailing,
    this.onPressed,
    this.destructive = false,
    super.key,
  });

  static const double height = 52;

  final String label;
  final Widget? trailing;
  final VoidCallback? onPressed;

  /// Draws the label in the warning colour. For the rows that take something away.
  final bool destructive;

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                label,
                style: NexusType.bodyMd.copyWith(
                  color: destructive ? NexusPalette.warning : colours.headingText,
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// A row that carries a switch. Passing a null [onChanged] leaves it visible but untouchable,
/// which is how a setting the account is not allowed to change has to read: hiding it would
/// leave no way to say why it is not there.
class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SettingsRow(
    label: label,
    trailing: Switch.adaptive(value: value, onChanged: onChanged),
  );
}

/// The mark on a row that opens a screen of its own.
class SettingsChevron extends StatelessWidget {
  const SettingsChevron({super.key});

  @override
  Widget build(BuildContext context) => Icon(
    CupertinoIcons.chevron_forward,
    size: 14,
    color: NexusColors.of(context).metaText,
  );
}
