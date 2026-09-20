import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../../core/ui/date_wheel.dart';
import '../../../../core/ui/inset_field.dart';

/// Where the content of every signed-out screen starts, form or notice, so the two do not sit
/// at different heights when one replaces the other.
const double authTopInset = 112;

/// The shell both auth screens sit in: the wordmark, a line about the product, and the form.
///
/// Shared rather than copied so the two screens cannot drift apart — they differ only in their
/// blurb, their fields and their footer.
class AuthPage extends StatelessWidget {
  const AuthPage({
    required this.blurb,
    required this.children,
    this.footer,
    super.key,
  });

  /// Below the status bar. Not centred: a form that jumps as fields are added reads as two
  /// different screens rather than one.
  static const double _topInset = authTopInset;

  final String blurb;
  final List<Widget> children;

  /// Sits at the foot of the screen rather than under the form. The way to the other auth
  /// screen is not part of the task in hand, and directly under the button it would be the
  /// second thing read after it.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      // The default already lifts the body clear of the keyboard, which is what keeps the
      // footer sitting just above it rather than behind it.
      body: GestureDetector(
        // Anywhere that is not a field or a control dismisses the keyboard. Translucent so
        // the taps that do belong to something still reach it: hit testing runs deepest
        // first, and this only catches what nothing else wanted.
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    top: _topInset,
                    left: NexusSpacing.screenMargin,
                    right: NexusSpacing.screenMargin,
                    bottom: NexusSpacing.xl,
                  ),
                  child: Column(
                    children: <Widget>[
                      Text(
                        'NexusLibrary',
                        // Outside the type ramp on purpose: the wordmark is set tighter and
                        // heavier than displayXl, a brand decision rather than a text tier.
                        style: NexusType.pageTitle.copyWith(color: colours.headingText),
                      ),
                      const SizedBox(height: NexusSpacing.xs),
                      Text(
                        blurb,
                        textAlign: TextAlign.center,
                        style: NexusType.bodySm.copyWith(
                          color: colours.metaText,
                        ),
                      ),
                      const SizedBox(height: NexusSpacing.xl),
                      ...children,
                    ],
                  ),
                ),
              ),
              if (footer != null)
                Padding(
                  padding: const EdgeInsets.only(
                    left: NexusSpacing.screenMargin,
                    right: NexusSpacing.screenMargin,
                    bottom: NexusSpacing.xs,
                  ),
                  child: footer,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A date in an [InsetCard], drawn as iOS draws its collapsed date picker: the label on the
/// left and, once a date is chosen, that date in a pill on the right.
///
/// Empty until something is picked rather than opening on a default. A prefilled date is one a
/// person can submit without ever looking at it, which is the wrong way for an age check to go.
class AuthDateField extends StatelessWidget {
  const AuthDateField({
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
  /// has no token for it.
  static const Color _fill = Color.fromRGBO(118, 118, 128, 0.12);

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
        color: _fill,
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
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    required this.action,
    required this.onPressed,
    this.prompt,
    super.key,
  });

  final String? prompt;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NexusSpacing.sm),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (prompt != null) ...<Widget>[
              Text(
                prompt!,
                style: NexusType.captionMd.copyWith(color: colours.metaText),
              ),
              const SizedBox(width: NexusSpacing.xxs),
            ],
            Text(
              action,
              style: NexusType.buttonMd.copyWith(color: colours.link),
            ),
          ],
        ),
      ),
    );
  }
}
