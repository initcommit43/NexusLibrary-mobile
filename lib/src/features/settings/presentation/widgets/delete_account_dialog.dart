import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../../core/ui/primary_button.dart';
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
    final deleted = await showDialog<bool>(
      context: context,
      barrierColor: _scrim,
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
    final colours = NexusColors.of(context);

    return Dialog(
      backgroundColor: colours.cardSurface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: _sideInset),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(NexusRadius.lg)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          NexusSpacing.screenMargin + NexusSpacing.xxs,
          NexusSpacing.lg,
          NexusSpacing.screenMargin + NexusSpacing.xxs,
          NexusSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Delete your account?',
              textAlign: TextAlign.center,
              style: NexusType.headingXl.copyWith(
                color: colours.headingText,
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
            const SizedBox(height: NexusSpacing.sm),
            Text(
              'This deletes your account and everything you have tracked — every shelf, '
              'rating and note. It cannot be undone.',
              textAlign: TextAlign.center,
              style: NexusType.bodySm.copyWith(color: colours.metaText),
            ),
            const SizedBox(height: NexusSpacing.lg + NexusSpacing.xxs),
            _PasswordField(
              controller: _password,
              enabled: !_working,
              onSubmitted: (_) => _delete(),
            ),
            if (_failure != null) ...<Widget>[
              const SizedBox(height: NexusSpacing.xs),
              Text(
                _failure!,
                textAlign: TextAlign.center,
                style: NexusType.captionMd.copyWith(color: NexusPalette.warning),
              ),
            ],
            const SizedBox(height: NexusSpacing.sm),
            PrimaryButton(
              label: 'Delete everything',
              busy: _working,
              destructive: true,
              onPressed: _delete,
            ),
            const SizedBox(height: NexusSpacing.sm),
            TextButton(
              onPressed: _working ? null : () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(
                foregroundColor: colours.link,
                padding: const EdgeInsets.symmetric(vertical: NexusSpacing.sm),
                textStyle: NexusType.buttonLg.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                ),
              ),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.controller,
    required this.enabled,
    required this.onSubmitted,
  });

  static const double _height = 44;

  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Container(
      height: _height,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
      decoration: BoxDecoration(
        // Sunk into the card in the page colour, so it reads as a well rather than a second
        // card stacked on the first.
        color: colours.pageSurface,
        border: Border.all(color: colours.hairline),
        borderRadius: BorderRadius.circular(NexusRadius.full),
      ),
      child: TextField(
        controller: controller,
        enabled: enabled,
        obscureText: true,
        autofocus: true,
        autofillHints: const <String>[AutofillHints.password],
        textInputAction: TextInputAction.done,
        onSubmitted: onSubmitted,
        style: NexusType.bodyMd.copyWith(color: colours.headingText),
        cursorColor: colours.link,
        decoration: InputDecoration(
          hintText: 'Password',
          hintStyle: NexusType.bodyMd.copyWith(color: colours.metaText),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

// Values the artboard draws that the design system has no token for.
const Color _scrim = Color.fromRGBO(0, 0, 0, 0.4);

/// Leaves the card the artboard's 320 wide on a 402 point screen.
const double _sideInset = 41;
