import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoIcons;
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
import '../../../routing/app_routes.dart';
import '../../home/presentation/widgets/glass_button.dart';
import 'widgets/auth_failure_text.dart';
import 'widgets/auth_notice.dart';
import 'widgets/auth_page.dart';

/// Where a mailed reset link lands. The token arrives in the link and is never shown.
///
/// Opens no session when it succeeds: holding the link proves the mailbox, not the password
/// just set, so the reader signs in with it afterwards.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({required this.token, super.key});

  /// Null when a mail client wrapped the link mid-URL and nothing survived to spend.
  final String? token;

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final TextEditingController _password = TextEditingController();
  final TextEditingController _repeat = TextEditingController();

  bool _saving = false;
  bool _done = false;
  Object? _failure;

  @override
  void initState() {
    super.initState();
    _password.addListener(_onTyped);
    _repeat.addListener(_onTyped);
  }

  @override
  void dispose() {
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  void _onTyped() => setState(() {});

  bool get _ready => _password.text.isNotEmpty && _repeat.text.isNotEmpty;

  void _toSignIn() => context.go(AppRoute.signIn.path);

  Future<void> _save(String token) async {
    if (!_ready || _saving) {
      return;
    }
    // Caught here rather than sent: the server only ever sees one of the two boxes.
    if (_password.text != _repeat.text) {
      setState(() => _failure = 'Those passwords do not match.');
      return;
    }

    setState(() {
      _saving = true;
      _failure = null;
    });
    try {
      await ref.read(authApiProvider).resetPassword(token: token, password: _password.text);
      if (mounted) {
        setState(() => _done = true);
      }
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() => _failure = failure);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final token = widget.token;
    // A form that can only fail once it is filled in is worse than saying so up front.
    if (token == null || token.isEmpty) {
      return AuthNotice(
        title: 'That link is incomplete',
        message: 'Open the link from the email exactly as it was sent.',
        action: 'Ask for a new link',
        onAction: () => context.go(AppRoute.forgotPassword.path),
        secondary: 'Back to sign in',
        onSecondary: _toSignIn,
      );
    }

    if (_done) {
      return AuthNotice(
        title: 'Password changed',
        message: 'Resetting it signed the account out everywhere it was still signed in.',
        action: 'Sign in',
        onAction: _toSignIn,
      );
    }

    final colours = NexusColors.of(context);
    final failure = _failure;

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            NexusSpacing.screenMargin,
            NexusSpacing.xs,
            NexusSpacing.screenMargin,
            NexusSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // A link opened cold has nothing beneath it to pop back to.
              GlassButton(
                icon: CupertinoIcons.chevron_back,
                onPressed: () => context.canPop() ? context.pop() : _toSignIn(),
              ),
              const SizedBox(height: NexusSpacing.md),
              Text(
                'Choose a new password',
                style: NexusType.pageTitle.copyWith(color: colours.headingText),
              ),
              const SizedBox(height: NexusSpacing.lg),
              AutofillGroup(
                child: InsetCard(
                  children: <Widget>[
                    InsetField(
                      controller: _password,
                      hint: 'New password',
                      obscure: true,
                      autofillHints: const <String>[AutofillHints.newPassword],
                    ),
                    InsetField(
                      controller: _repeat,
                      hint: 'Repeat password',
                      obscure: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const <String>[AutofillHints.newPassword],
                      onSubmitted: (_) => unawaited(_save(token)),
                    ),
                  ],
                ),
              ),
              if (failure != null) ...<Widget>[
                const SizedBox(height: NexusSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: failure is String
                      ? AuthFailureText.message(failure)
                      : AuthFailureText(error: failure),
                ),
              ],
              const SizedBox(height: NexusSpacing.lg),
              PrimaryButton(
                label: 'Set password',
                busy: _saving,
                onPressed: _ready ? () => unawaited(_save(token)) : null,
              ),
              const SizedBox(height: NexusSpacing.xs),
              SizedBox(
                width: double.infinity,
                child: Text(
                  'A reset link works for 30 minutes after it is sent.',
                  textAlign: TextAlign.center,
                  style: NexusType.captionMd.copyWith(color: colours.metaText),
                ),
              ),
              const SizedBox(height: NexusSpacing.sm),
              AuthFooterLink(action: 'Back to sign in', onPressed: _toSignIn),
            ],
          ),
        ),
      ),
    );
  }
}
