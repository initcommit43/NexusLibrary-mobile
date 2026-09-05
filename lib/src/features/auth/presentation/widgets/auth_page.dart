import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';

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
  static const double _topInset = 112;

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
      body: SafeArea(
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
                      style: NexusType.displayXl.copyWith(
                        color: colours.headingText,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -3,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: NexusSpacing.xs),
                    Text(
                      blurb,
                      textAlign: TextAlign.center,
                      style: NexusType.bodySm.copyWith(color: colours.metaText),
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
    );
  }
}

/// One field in an [InsetCard]. Borderless: the card and its separators draw the structure,
/// so a border of its own would be a second box around the same thing.
class AuthField extends StatelessWidget {
  const AuthField({
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      onSubmitted: onSubmitted,
      style: NexusType.bodyMd.copyWith(color: colours.headingText),
      cursorColor: colours.link,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: NexusType.bodyMd.copyWith(color: colours.metaText),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: NexusSpacing.md,
          vertical: NexusSpacing.md,
        ),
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
              Text(prompt!, style: NexusType.captionMd.copyWith(color: colours.metaText)),
              const SizedBox(width: NexusSpacing.xxs),
            ],
            Text(action, style: NexusType.buttonMd.copyWith(color: colours.link)),
          ],
        ),
      ),
    );
  }
}
