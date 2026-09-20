import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/inset_card.dart';
import '../../../core/ui/inset_field.dart';
import '../../../core/ui/primary_button.dart';
import '../../home/presentation/widgets/glass_button.dart';
import '../application/account_controller.dart';

/// Changing the password, which also ends every other session the old one could have reached.
///
/// The current password is asked for as well: the session on this device says the phone was
/// unlocked, not that the person holding it is the one who owns the account.
class PasswordEditScreen extends ConsumerStatefulWidget {
  const PasswordEditScreen({super.key});

  /// What the server accepts. Checked here only to keep the button from sending something it
  /// would certainly refuse; the server checks it again and its message is the one shown.
  static const int minimumLength = 12;

  @override
  ConsumerState<PasswordEditScreen> createState() => _PasswordEditScreenState();
}

class _PasswordEditScreenState extends ConsumerState<PasswordEditScreen> {
  final TextEditingController _current = TextEditingController();
  final TextEditingController _next = TextEditingController();

  bool _saving = false;
  Object? _failure;

  @override
  void initState() {
    super.initState();
    // The button turns on and off as these are typed into, so both have to be watched.
    _current.addListener(_onTyped);
    _next.addListener(_onTyped);
  }

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  void _onTyped() => setState(() {});

  bool get _ready =>
      _current.text.isNotEmpty && _next.text.length >= PasswordEditScreen.minimumLength;

  Future<void> _save() async {
    if (!_ready) {
      return;
    }

    setState(() {
      _saving = true;
      _failure = null;
    });
    try {
      await ref
          .read(accountControllerProvider.notifier)
          .changePassword(currentPassword: _current.text, newPassword: _next.text);
      if (mounted) {
        context.pop();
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
    final colours = NexusColors.of(context);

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
              GlassButton(
                icon: CupertinoIcons.chevron_back,
                onPressed: () => context.pop(),
              ),
              const SizedBox(height: NexusSpacing.md),
              Text(
                'Password',
                style: NexusType.pageTitle.copyWith(color: colours.headingText),
              ),
              const SizedBox(height: NexusSpacing.xs),
              Text(
                'Your current password is needed as well. Being signed in on this device is '
                'not proof it is you.',
                style: NexusType.bodySm.copyWith(color: colours.metaText),
              ),
              const SizedBox(height: NexusSpacing.lg),
              AutofillGroup(
                child: InsetCard(
                  children: <Widget>[
                    InsetField(
                      controller: _current,
                      hint: 'Current password',
                      obscure: true,
                      autofillHints: const <String>[AutofillHints.password],
                    ),
                    InsetField(
                      controller: _next,
                      hint: 'New password',
                      obscure: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const <String>[AutofillHints.newPassword],
                      onSubmitted: (_) => _save(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: NexusSpacing.xs),
              Text(
                'At least ${PasswordEditScreen.minimumLength} characters.',
                style: NexusType.captionMd.copyWith(color: colours.metaText),
              ),
              if (_failure != null) ...<Widget>[
                const SizedBox(height: NexusSpacing.md),
                Text(
                  _describe(_failure!),
                  style: NexusType.captionMd.copyWith(color: colours.metaText),
                ),
              ],
              const SizedBox(height: NexusSpacing.lg),
              PrimaryButton(
                label: 'Change password',
                busy: _saving,
                onPressed: _ready ? _save : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _describe(Object failure) {
    if (failure is ServerFailure && failure.fieldErrors.isNotEmpty) {
      return failure.fieldErrors.values.join('\n');
    }
    return failure is ApiFailure ? failure.message : 'That did not work. Please try again.';
  }
}
