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
import '../../auth/application/auth_controller.dart';
import '../../home/presentation/widgets/glass_button.dart';
import '../application/account_controller.dart';
import '../domain/profile_update.dart';

/// Changing the name on the account, or the address it is reached at.
///
/// Both boxes start at what is already stored, and only what actually changed is sent: the
/// server leaves an omitted field alone, so sending an untouched email back would be asking it
/// to re-check an address for no reason.
class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final TextEditingController _username = TextEditingController();
  final TextEditingController _email = TextEditingController();

  /// Seeded once. Watching the reader would overwrite what someone is in the middle of typing
  /// the moment anything else touched the account.
  bool _seeded = false;

  bool _saving = false;
  Object? _failure;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final username = _username.text.trim();
    final email = _email.text.trim();
    final reader = ref.read(authControllerProvider).value;
    if (username.isEmpty || email.isEmpty || reader == null) {
      return;
    }

    final update = ProfileUpdate(
      username: username == reader.username ? null : username,
      email: email == reader.email ? null : email,
    );
    if (update.username == null && update.email == null) {
      return;
    }

    setState(() {
      _saving = true;
      _failure = null;
    });
    try {
      await ref.read(accountControllerProvider.notifier).updateProfile(update);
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
    final reader = ref.watch(authControllerProvider).value;

    if (!_seeded && reader != null) {
      _seeded = true;
      _username.text = reader.username;
      _email.text = reader.email;
    }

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
                'Username and email',
                style: NexusType.displayXl.copyWith(
                  color: colours.headingText,
                  fontWeight: FontWeight.w600,
                  // Matches every other page title. The design has since loosened this to
                  // -3% (about -1 here), which the app has not followed yet; a lone -1 would
                  // just make this title the odd one out.
                  letterSpacing: -3,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: NexusSpacing.xs),
              Text(
                'Change either and save.',
                style: NexusType.bodySm.copyWith(color: colours.metaText),
              ),
              const SizedBox(height: NexusSpacing.lg),
              AutofillGroup(
                child: InsetCard(
                  children: <Widget>[
                    InsetField(
                      controller: _username,
                      hint: 'Username',
                      autofillHints: const <String>[AutofillHints.newUsername],
                    ),
                    InsetField(
                      controller: _email,
                      hint: 'Email',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autofillHints: const <String>[AutofillHints.email],
                      onSubmitted: (_) => _save(),
                    ),
                  ],
                ),
              ),
              if (_failure != null) ...<Widget>[
                const SizedBox(height: NexusSpacing.md),
                Text(
                  _describe(_failure!),
                  style: NexusType.captionMd.copyWith(color: colours.metaText),
                ),
              ],
              const SizedBox(height: NexusSpacing.lg),
              PrimaryButton(label: 'Save', busy: _saving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }

  /// The server names its own fields — `username`, `email` — and those are the words on the
  /// boxes here, so its messages are shown as sent rather than remapped.
  String _describe(Object failure) {
    if (failure is ServerFailure && failure.fieldErrors.isNotEmpty) {
      return failure.fieldErrors.values.join('\n');
    }
    return failure is ApiFailure ? failure.message : 'That did not work. Please try again.';
  }
}
