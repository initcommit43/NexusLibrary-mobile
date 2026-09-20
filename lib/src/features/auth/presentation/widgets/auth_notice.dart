import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../../core/ui/primary_button.dart';
import 'auth_page.dart';

/// A signed-out screen that has nothing to fill in: it says what happened and offers the one
/// move left.
///
/// Replaces the form it came from rather than sitting above it. Half of these follow a request
/// that succeeded and half follow one the deployment refused, and in neither case is there a
/// box left worth showing — a form under "this app is not taking new accounts" would only
/// invite it to be filled in again.
///
/// No wordmark, unlike [AuthPage]. The heading is the message, and a brand line above it would
/// push the one sentence that matters below the fold on a small phone.
class AuthNotice extends StatelessWidget {
  const AuthNotice({
    required this.title,
    required this.message,
    required this.action,
    required this.onAction,
    this.busy = false,
    this.secondary,
    this.onSecondary,
    super.key,
  });

  final String title;
  final String message;

  final String action;
  final VoidCallback? onAction;

  /// Holds the button while a resend is in flight.
  final bool busy;

  /// The way out that is not the obvious one — going back to sign in, or signing out.
  final String? secondary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            top: authTopInset,
            left: NexusSpacing.screenMargin,
            right: NexusSpacing.screenMargin,
            bottom: NexusSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: NexusType.pageTitle.copyWith(color: colours.headingText)),
              const SizedBox(height: NexusSpacing.xs),
              Text(message, style: NexusType.bodySm.copyWith(color: colours.metaText)),
              const SizedBox(height: NexusSpacing.lg),
              PrimaryButton(label: action, busy: busy, onPressed: onAction),
              if (secondary != null) ...<Widget>[
                const SizedBox(height: NexusSpacing.xs),
                AuthFooterLink(action: secondary!, onPressed: onSecondary ?? () {}),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
