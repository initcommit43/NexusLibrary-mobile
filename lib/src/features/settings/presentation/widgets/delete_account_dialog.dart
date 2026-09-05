import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../application/account_controller.dart';

/// Asks for the password, then closes the account for good.
///
/// The password is asked for again although the reader is already signed in: a phone left
/// unlocked on a table should not be enough to take the account with it. The server insists
/// on it too, so this is not the client inventing a hurdle.
class DeleteAccountDialog extends ConsumerStatefulWidget {
  const DeleteAccountDialog({super.key});

  /// Resolves true once the account is gone, so the caller can stop showing its screen.
  static Future<bool> show(BuildContext context) async {
    final deleted = await showCupertinoDialog<bool>(
      context: context,
      // Deliberately not dismissible by tapping away: the field holds a password, and a
      // stray tap losing it mid-type is worse than an extra Cancel.
      barrierDismissible: false,
      builder: (context) => const DeleteAccountDialog(),
    );
    return deleted ?? false;
  }

  @override
  ConsumerState<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<DeleteAccountDialog> {
  final TextEditingController _password = TextEditingController();

  String? _failure;
  bool _working = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (_password.text.isEmpty || _working) return;
    setState(() {
      _working = true;
      _failure = null;
    });

    try {
      await ref.read(accountControllerProvider.notifier).deleteAccount(_password.text);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _failure = failure.message;
          _working = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoAlertDialog(
      title: const Text('Delete your account?'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: 8),
          const Text(
            'Everything you have tracked goes with it. This cannot be undone.',
          ),
          const SizedBox(height: 16),
          CupertinoTextField(
            controller: _password,
            obscureText: true,
            enabled: !_working,
            autofocus: true,
            placeholder: 'Password',
            onSubmitted: (_) => _delete(),
          ),
          if (_failure != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              _failure!,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: NexusPalette.warning),
            ),
          ],
        ],
      ),
      actions: <Widget>[
        CupertinoDialogAction(
          onPressed: _working ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: _working ? null : _delete,
          child: Text(_working ? 'Deleting…' : 'Delete'),
        ),
      ],
    );
  }
}
