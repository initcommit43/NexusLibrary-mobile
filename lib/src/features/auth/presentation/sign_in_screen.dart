import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/nexus_spacing.dart';
import '../../../core/ui/inset_card.dart';
import '../../../core/ui/inset_field.dart';
import '../../../core/ui/primary_button.dart';
import '../../../routing/app_routes.dart';
import '../application/auth_controller.dart';
import 'widgets/auth_failure_text.dart';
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
    ref.read(authControllerProvider.notifier).signIn(
      login: _login.text.trim(),
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);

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
