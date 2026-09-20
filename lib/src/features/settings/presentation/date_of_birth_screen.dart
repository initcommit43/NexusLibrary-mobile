import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/inset_card.dart';
import '../../../core/ui/inset_date_field.dart';
import '../../../core/ui/primary_button.dart';
import '../../home/presentation/widgets/glass_button.dart';
import '../application/content_settings.dart';

/// Declares the date of birth for an account made before registration asked for one.
///
/// Set once and never editable, which is the whole point of it: a birth date that could be
/// changed would be a key to the 18+ switch rather than a check on it. So the screen says so
/// before the button rather than after it.
class DateOfBirthScreen extends ConsumerStatefulWidget {
  const DateOfBirthScreen({super.key});

  @override
  ConsumerState<DateOfBirthScreen> createState() => _DateOfBirthScreenState();
}

class _DateOfBirthScreenState extends ConsumerState<DateOfBirthScreen> {
  DateTime? _dateOfBirth;
  bool _saving = false;
  Object? _failure;

  Future<void> _save() async {
    final chosen = _dateOfBirth;
    if (chosen == null) {
      return;
    }

    setState(() {
      _saving = true;
      _failure = null;
    });
    try {
      await ref.read(contentSettingsProvider.notifier).declareDateOfBirth(chosen);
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
              GlassButton(
                icon: CupertinoIcons.chevron_back,
                onPressed: () => context.pop(),
              ),
              const SizedBox(height: NexusSpacing.md),
              Text(
                'Add your date of birth',
                style: NexusType.pageTitle.copyWith(color: colours.headingText),
              ),
              const SizedBox(height: NexusSpacing.xs),
              Text(
                'Your account was made before we asked for one, so the 18+ switch stays off '
                'until you add it.',
                style: NexusType.bodySm.copyWith(color: colours.metaText),
              ),
              const SizedBox(height: NexusSpacing.lg),
              InsetCard(
                children: <Widget>[
                  InsetDateField(
                    label: 'Date of birth',
                    value: _dateOfBirth,
                    onChanged: (picked) => setState(() => _dateOfBirth = picked),
                  ),
                ],
              ),
              const SizedBox(height: NexusSpacing.xs),
              Text(
                failure is ApiFailure
                    ? _describe(failure)
                    : 'It can be set once and cannot be changed afterwards, so check it '
                          'before saving.',
                style: NexusType.captionMd.copyWith(color: colours.metaText),
              ),
              const SizedBox(height: NexusSpacing.lg),
              PrimaryButton(
                label: 'Save date of birth',
                busy: _saving,
                onPressed: _dateOfBirth == null ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The age rule is the server's, so what it says about the date is what is shown.
  String _describe(ApiFailure failure) {
    if (failure is ServerFailure && failure.fieldErrors.isNotEmpty) {
      return failure.fieldErrors.values.join('\n');
    }
    return failure.message;
  }
}
