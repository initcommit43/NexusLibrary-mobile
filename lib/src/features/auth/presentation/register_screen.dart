import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/nexus_spacing.dart';
import '../../../core/ui/inset_card.dart';
import '../../../core/ui/primary_button.dart';
import '../application/auth_controller.dart';
import 'widgets/auth_failure_text.dart';
import 'widgets/auth_page.dart';

/// Where a new reader creates an account.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_email.text.trim().isEmpty ||
        _username.text.trim().isEmpty ||
        _password.text.isEmpty) {
      return;
    }
    ref.read(authControllerProvider.notifier).register(
      email: _email.text.trim(),
      username: _username.text.trim(),
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);

    return AuthPage(
      blurb: 'One Library to rule them all',
      children: <Widget>[
        AutofillGroup(
          child: InsetCard(
            children: <Widget>[
              AuthField(
                controller: _email,
                hint: 'Email',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const <String>[AutofillHints.email],
              ),
              AuthField(
                controller: _username,
                hint: 'Username',
                autofillHints: const <String>[AutofillHints.newUsername],
              ),
              AuthField(
                controller: _password,
                hint: 'Password',
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const <String>[AutofillHints.newPassword],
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
        PrimaryButton(label: 'Create account', busy: auth.isLoading, onPressed: _submit),
        const SizedBox(height: NexusSpacing.xs),
        AuthFooterLink(
          prompt: 'Already have an account?',
          action: 'Sign in',
          // Back rather than a fresh push, so signing in and registering cannot stack up.
          onPressed: () => context.pop(),
        ),
      ],
    );
  }
}
