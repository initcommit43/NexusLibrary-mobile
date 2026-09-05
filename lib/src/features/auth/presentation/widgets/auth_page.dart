import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';

/// The shell both auth screens sit in: the wordmark, a line about the product, and the form.
///
/// Shared rather than copied so the two screens cannot drift apart — they differ only in their
/// blurb, their fields and their footer.
class AuthPage extends StatelessWidget {
  const AuthPage({required this.blurb, required this.children, super.key});

  /// Below the status bar. Not centred: a form that jumps as fields are added reads as two
  /// different screens rather than one.
  static const double _topInset = 112;

  final String blurb;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        child: SingleChildScrollView(
          // The keyboard takes most of the screen on a phone, so the form scrolls under it
          // rather than being squeezed.
          padding: EdgeInsets.only(
            top: _topInset,
            left: NexusSpacing.screenMargin,
            right: NexusSpacing.screenMargin,
            bottom: MediaQuery.viewInsetsOf(context).bottom + NexusSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Text(
                'NexusLibrary',
                // Outside the type ramp on purpose: the wordmark is set tighter and heavier
                // than displayXl, which is a brand decision rather than a text tier.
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

/// The line under the button that sends you to the other auth screen.
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    required this.prompt,
    required this.action,
    required this.onPressed,
    super.key,
  });

  final String prompt;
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
            Text(prompt, style: NexusType.captionMd.copyWith(color: colours.metaText)),
            const SizedBox(width: NexusSpacing.xxs),
            Text(action, style: NexusType.buttonMd.copyWith(color: colours.link)),
          ],
        ),
      ),
    );
  }
}
