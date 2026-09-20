import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/nexus_spacing.dart';
import '../../../core/ui/inset_card.dart';
import '../../../core/ui/inset_field.dart';
import '../../../core/ui/primary_button.dart';
import '../application/auth_controller.dart';
import '../domain/agreement.dart';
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
  final TextEditingController _confirm = TextEditingController();
  DateTime? _dateOfBirth;

  /// Set when the two passwords disagree. Checked here rather than at the server because it
  /// is a typo in one box, not a question about the account.
  bool _mismatch = false;

  @override
  void dispose() {
    _email.dispose();
    _username.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    // No age check here: the server decides who is old enough, and a refusal comes back as a
    // field error like any other.
    final dateOfBirth = _dateOfBirth;
    if (_email.text.trim().isEmpty ||
        _username.text.trim().isEmpty ||
        dateOfBirth == null ||
        _password.text.isEmpty ||
        _confirm.text.isEmpty) {
      return;
    }
    if (_password.text != _confirm.text) {
      setState(() => _mismatch = true);
      return;
    }
    setState(() => _mismatch = false);
    ref.read(authControllerProvider.notifier).register(
      email: _email.text.trim(),
      username: _username.text.trim(),
      password: _password.text,
      dateOfBirth: dateOfBirth,
      // Empty until this form draws the consent block. The server reads that as a client
      // predating the field and records the terms and privacy policy, which leaves the EULA
      // outstanding for the next sign-in rather than failing the sign-up.
      acceptedAgreements: const <AcceptedAgreement>[],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);

    return AuthPage(
      blurb: 'One Library to rule them all',
      footer: AuthFooterLink(
        prompt: 'Already have an account?',
        action: 'Sign in',
        // Back rather than a fresh push, so signing in and registering cannot stack up.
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
                autofillHints: const <String>[AutofillHints.email],
              ),
              InsetField(
                controller: _username,
                hint: 'Username',
                autofillHints: const <String>[AutofillHints.newUsername],
              ),
              AuthDateField(
                label: 'Date of birth',
                value: _dateOfBirth,
                onChanged: (date) => setState(() => _dateOfBirth = date),
              ),
              InsetField(
                controller: _password,
                hint: 'Password',
                obscure: true,
                autofillHints: const <String>[AutofillHints.newPassword],
              ),
              InsetField(
                controller: _confirm,
                hint: 'Confirm password',
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const <String>[AutofillHints.newPassword],
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        if (_mismatch) ...<Widget>[
          const SizedBox(height: NexusSpacing.md),
          const AuthFailureText.message('Those passwords do not match.'),
        ] else if (auth.hasError) ...<Widget>[
          const SizedBox(height: NexusSpacing.md),
          AuthFailureText(error: auth.error!),
        ],
        const SizedBox(height: NexusSpacing.lg),
        PrimaryButton(label: 'Create account', busy: auth.isLoading, onPressed: _submit),
      ],
    );
  }
}
