import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';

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
