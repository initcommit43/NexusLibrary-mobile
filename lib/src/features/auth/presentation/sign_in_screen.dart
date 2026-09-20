import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/ui/inset_card.dart';
import '../../../core/ui/inset_field.dart';
import '../../../core/ui/primary_button.dart';
import '../../../routing/app_routes.dart';
import '../application/auth_controller.dart';
import '../domain/auth_refusals.dart';
import 'widgets/auth_failure_text.dart';
import 'widgets/auth_notice.dart';
import 'widgets/auth_page.dart';

/// Where a returning reader signs in.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final TextEditingController _login = TextEditingController();
  final TextEditingController _password = TextEditingController();

  /// What was typed into the first box when the server said the address was unconfirmed.
  /// Held rather than re-read, because the notice replaces the form the box was in.
  String? _unconfirmed;

  /// A resend is answered the same way whatever the server did with it, so this only ever
  /// moves forward: idle, sending, sent.
  bool _resending = false;
  bool _resent = false;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    // Nothing is validated here beyond emptiness, not even whether a username or an address
    // was typed. The server is the authority on that and on whether it goes with the password,
    // and a second opinion on the client would only be another thing to keep in step with it.
    if (_login.text.trim().isEmpty || _password.text.isEmpty) return;
    unawaited(_signIn());
  }

  Future<void> _signIn() async {
    final typed = _login.text.trim();
    await ref
        .read(authControllerProvider.notifier)
        .signIn(login: typed, password: _password.text);
    if (!mounted) return;

    // A right password on an unconfirmed address is not a refusal the form can answer: the
    // next move is in another app entirely, and the reader needs to be told which inbox.
    final error = ref.read(authControllerProvider).error;
    if (error is ApiFailure && error.isEmailUnverified) {
      setState(() => _unconfirmed = typed);
    }
  }

  Future<void> _resend(String address) async {
    setState(() => _resending = true);
    try {
      await ref.read(authControllerProvider.notifier).resendVerification(address);
    } on ApiFailure {
      // Deliberately not reported. Whether the address was over its cap, or has no account,
      // or was sent one, the answer a reader gets has to be the same — anything else would
      // say whether an account exists.
    } finally {
      if (mounted) {
        setState(() {
          _resending = false;
          _resent = true;
        });
      }
    }
  }

  /// Signing in by username leaves no address to show or to send another link to.
  String? get _address {
    final typed = _unconfirmed;
    return typed != null && typed.contains('@') ? typed : null;
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);

    if (_unconfirmed != null) {
      final address = _address;
      return AuthNotice(
        title: 'Confirm your email first',
        message: 'Your account is waiting on the link we sent to '
            '${address ?? 'your email address'}. Follow it, then sign in.',
        action: _resent ? 'Another link is on its way.' : 'Send it again',
        busy: _resending,
        // Nothing to send another link to, and nothing to say about it once one has gone.
        onAction: address == null || _resent ? null : () => unawaited(_resend(address)),
        secondary: 'Back to sign in',
        onSecondary: () => setState(() {
          _unconfirmed = null;
          _resent = false;
        }),
      );
    }

    return AuthPage(
      blurb: 'Track all your media in one spot',
      footer: AuthFooterLink(
        prompt: 'New here?',
        action: 'Create an account',
        // Pushed rather than swapped, so the back swipe returns here.
        onPressed: () => context.pushNamed(AppRoute.register.name),
      ),
      children: <Widget>[
        AutofillGroup(
          child: InsetCard(
            children: <Widget>[
              InsetField(
                controller: _login,
                hint: 'Username or email',
                // Still the address keyboard: it puts the @ an address needs on the first
                // layer, and a username loses nothing by it.
                keyboardType: TextInputType.emailAddress,
                autofillHints: const <String>[AutofillHints.username],
              ),
              InsetField(
                controller: _password,
                hint: 'Password',
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const <String>[AutofillHints.password],
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        if (auth.hasError) ...<Widget>[
          const SizedBox(height: NexusSpacing.md),
          AuthFailureText(error: auth.error!),
        ],
        const SizedBox(height: NexusSpacing.lg),
        PrimaryButton(label: 'Sign in', busy: auth.isLoading, onPressed: _submit),
        const SizedBox(height: NexusSpacing.xs),
        // Belongs beside the password it is about. The reset flow is not built yet, so this
        // leads nowhere until it is.
        AuthFooterLink(action: 'Forgot password?', onPressed: () {}),
      ],
    );
  }
}
