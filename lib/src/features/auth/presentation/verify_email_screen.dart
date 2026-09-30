import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';
import '../../../routing/app_routes.dart';
import 'widgets/auth_notice.dart';

enum _Outcome { checking, confirmed, expired, failed }

/// Where a mailed confirmation link lands.
///
/// The link is spent the moment the screen opens, once: it is single-use, so a second try
/// would report the first one's success as a dead link.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({required this.token, super.key});

  final String? token;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  late _Outcome _outcome;

  @override
  void initState() {
    super.initState();
    final token = widget.token;
    if (token == null || token.isEmpty) {
      // A link cut short spends nothing, and the way out is the same as for a dead one.
      _outcome = _Outcome.expired;
      return;
    }
    _outcome = _Outcome.checking;
    _verify(token);
  }

  Future<void> _verify(String token) async {
    _Outcome outcome;
    try {
      await ref.read(authApiProvider).verifyEmail(token);
      outcome = _Outcome.confirmed;
    } on ApiFailure catch (failure) {
      outcome = failure is ServerFailure && failure.status == 410
          ? _Outcome.expired
          : _Outcome.failed;
    }
    if (mounted) {
      setState(() => _outcome = outcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    void toSignIn() => context.go(AppRoute.signIn.path);

    return switch (_outcome) {
      // The button is held rather than left out, so it does not arrive under the reader's
      // thumb a moment later.
      _Outcome.checking => const AuthNotice(
        title: 'Confirming your email',
        message: 'One moment.',
        action: 'Sign in',
        onAction: null,
        busy: true,
      ),
      _Outcome.confirmed => AuthNotice(
        title: 'Email confirmed',
        message: 'Your account is ready.',
        action: 'Sign in',
        onAction: toSignIn,
      ),
      _Outcome.expired => AuthNotice(
        title: 'That link has expired',
        message: 'Confirmation links work once and expire after two days. Sign in with your '
            'email and password and you can ask for a new one.',
        action: 'Go to sign in',
        onAction: toSignIn,
      ),
      _Outcome.failed => AuthNotice(
        title: 'Something went wrong',
        message: 'We could not confirm your email just now. Try the link again in a moment.',
        action: 'Go to sign in',
        onAction: toSignIn,
      ),
    };
  }
}
