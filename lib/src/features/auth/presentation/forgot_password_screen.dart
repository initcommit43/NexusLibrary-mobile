import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/inset_card.dart';
import '../../../core/ui/inset_field.dart';
import '../../../core/ui/primary_button.dart';
import '../application/reset_link_cooldown.dart';
import 'widgets/auth_failure_text.dart';
import 'widgets/auth_notice.dart';
import 'widgets/auth_page.dart';

/// Asks for a link to set a new password.
///
/// The server answers the same way whatever happened — no account, a real account, and an
/// address already over its cap of five links an hour are deliberately indistinguishable — so
/// this can only ever say that a link is on its way *if* the address has an account. Saying
/// anything more definite would answer a question the endpoint exists to refuse.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _email = TextEditingController();

  bool _sending = false;
  bool _sent = false;
  Object? _failure;

  @override
  void initState() {
    super.initState();
    // The hold is per address, so the button has to re-decide as the box changes.
    _email.addListener(_onTyped);
  }

  void _onTyped() => setState(() {});

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final address = _email.text.trim();
    final cooldown = ref.read(resetLinkCooldownProvider.notifier);
    if (address.isEmpty || _sending || cooldown.holds(address)) {
      return;
    }

    setState(() {
      _sending = true;
      _failure = null;
    });
    try {
      await ref.read(authApiProvider).forgotPassword(address);
      // Started on the answer, not on the tap: a request that never landed asked for nothing
      // and should not hold the button.
      cooldown.start(address);
      if (mounted) {
        setState(() => _sent = true);
      }
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() => _failure = failure);
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watched rather than read, so the button frees itself when the hold lets go.
    ref.watch(resetLinkCooldownProvider);
    final held = ref.read(resetLinkCooldownProvider.notifier).holds(_email.text);

    if (_sent) {
      return AuthNotice(
        title: 'Check your email',
        message: 'If that address has an account, a reset link is on its way. It works for '
            '30 minutes.',
        action: 'Back to sign in',
        onAction: () => context.pop(),
      );
    }

    return AuthPage(
      blurb: 'Track all your media in one spot',
      footer: AuthFooterLink(
        prompt: 'Remembered it?',
        action: 'Sign in',
        onPressed: () => context.pop(),
      ),
      children: <Widget>[
        AutofillGroup(
          child: InsetCard(
            children: <Widget>[
              InsetField(
                controller: _email,
                hint: 'Email',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const <String>[AutofillHints.email],
                onSubmitted: (_) => unawaited(_send()),
              ),
            ],
          ),
        ),
        if (_failure != null) ...<Widget>[
          const SizedBox(height: NexusSpacing.md),
          AuthFailureText(error: _failure!),
        ] else if (held) ...<Widget>[
          const SizedBox(height: NexusSpacing.md),
          Text(
            'A link was just asked for. You can ask for another in a minute.',
            textAlign: TextAlign.center,
            style: NexusType.captionMd.copyWith(color: NexusColors.of(context).metaText),
          ),
        ],
        const SizedBox(height: NexusSpacing.lg),
        PrimaryButton(
          label: 'Send reset link',
          busy: _sending,
          onPressed: held ? null : () => unawaited(_send()),
        ),
      ],
    );
  }
}
