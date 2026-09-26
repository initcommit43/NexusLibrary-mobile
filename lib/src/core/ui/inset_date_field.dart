import 'package:flutter/material.dart';

import '../theme/nexus_colors.dart';
import '../theme/nexus_spacing.dart';
import '../theme/nexus_type.dart';
import 'date_wheel.dart';
import 'inset_field.dart';

/// A date in an [InsetCard], drawn as iOS draws its collapsed date picker: the label on the
/// left and, once a date is chosen, that date in a pill on the right.
///
/// Empty until something is picked rather than opening on a default. A prefilled date is one a
/// person can submit without ever looking at it, which is the wrong way for an age check to go.
class InsetDateField extends StatelessWidget {
  const InsetDateField({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// The earliest birth date the server accepts. The wheel stops there rather than offering
  /// years that would only come back refused.
  static final DateTime _earliest = DateTime(1900);

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) {
    final now = DateTime.now();
    // Midnight rather than now: the picker asserts its initial date is not past its maximum,
    // and a wheel with no time column has nowhere to show the difference.
    final today = DateTime(now.year, now.month, now.day);

    return showDateWheel(
      context,
      initial: value ?? today,
      earliest: _earliest,
      latest: today,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final picked = value;

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GestureDetector(
          onTap: () => _pick(context),
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Padding(
                  padding: insetFieldPadding,
                  child: Text(
                    label,
                    style: NexusType.bodyMd.copyWith(
                      color: picked == null ? colours.metaText : colours.headingText,
                    ),
                  ),
                ),
              ),
              if (picked != null)
                Padding(
                  padding: const EdgeInsets.only(right: NexusSpacing.md),
                  child: _DatePill(date: picked),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DatePill extends StatelessWidget {
  const _DatePill({required this.date});

  /// Apple's `tertiarySystemFill`, which is what iOS fills this pill with. The design system
  /// has no token for it, so both appearances are Apple's own values rather than a derivation.
  static const Color _lightFill = Color.fromRGBO(118, 118, 128, 0.12);
  static const Color _darkFill = Color.fromRGBO(118, 118, 128, 0.24);

  static const double _height = 34;

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Container(
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.sm),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? _darkFill : _lightFill,
        borderRadius: BorderRadius.circular(NexusRadius.full),
      ),
      child: Text(
        shortDate(date),
        style: NexusType.bodyMd.copyWith(color: colours.headingText),
      ),
    );
  }
}

/// A link under the form, or at the foot of the screen.
///
/// The prompt is optional: "Forgot password?" is the whole thought, where the way to the other
/// screen needs a question in front of it.
