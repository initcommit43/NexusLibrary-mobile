import 'package:flutter/cupertino.dart'
    show
        CupertinoAlertDialog,
        CupertinoColors,
        CupertinoDialogAction,
        CupertinoIcons,
        showCupertinoDialog;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/media_type.dart';
import '../../../../core/domain/progress_unit.dart';
import '../../../../core/domain/source.dart';
import '../../../../core/domain/tracking_status.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../../core/ui/date_wheel.dart';
import '../../../../core/ui/inset_card.dart';
import '../../../home/domain/nexus_module.dart';
import '../../application/library_controller.dart';
import '../../application/tracked_status.dart';
import '../../domain/entry_edit.dart';
import '../../domain/entry_subject.dart';
import '../../domain/tracked_item.dart';

/// Opens the sheet for editing one entry in the reader's library.
///
/// Nothing is written until the checkmark: closing the sheet any other way leaves the entry as
/// it was. Delete is the exception, and acts at once.
Future<void> showEditEntrySheet(BuildContext context, {required TrackedItem entry}) =>
    _showSheet(context, EntrySubject.tracked(entry));

Future<void> _showSheet(BuildContext context, EntrySubject subject) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: NexusColors.of(context).pageSurface,
    barrierColor: _scrim,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(_sheetRadius)),
    ),
    builder: (_) => EditEntrySheet(subject: subject),
  );
}

/// Opens the sheet from a cover's status menu, which knows the title but not the entry.
///
/// The same sheet either way: on a title already in the library it opens on that entry, and on
/// one that is not it opens empty, where saving is what adds it.
Future<void> showEditSheetForTitle(
  BuildContext context,
  WidgetRef ref, {
  required Source source,
  required String externalId,
  MediaType? mediaType,
  int? progressMax,
  ProgressUnit? progressUnit,
}) {
  final entry = ref.read(trackedEntryProvider(source, externalId));
  return _showSheet(
    context,
    entry != null
        ? EntrySubject.tracked(entry)
        : EntrySubject.untracked(
            source: source,
            externalId: externalId,
            mediaType: mediaType,
            progressMax: progressMax,
            progressUnit: progressUnit,
          ),
  );
}

// Values the artboard draws that the design system has no token for.
const Color _scrim = Color.fromRGBO(0, 0, 0, 0.4);
const double _sheetRadius = 26;
const Color _lightFieldFill = Color(0xFFFFFFFF);
const Color _lightFieldBorder = Color(0xFFE4E4E8);
const List<BoxShadow> _buttonShadow = <BoxShadow>[
  BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.08), offset: Offset(0, 2), blurRadius: 8),
];

const Color _lightStepperDivider = Color.fromRGBO(0, 0, 0, 0.15);

// Light draws fields and the close button in iOS's own white and grey, which no token carries;
// dark has no such values, so those parts fall back to the card surface and hairline.
bool _isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

Color _fieldFill(BuildContext context) =>
    _isDark(context) ? NexusColors.of(context).cardSurface : _lightFieldFill;

/// The status menu's order, which is the web's: what the reader is doing now first, what they
/// gave up on last.
const List<TrackingStatus> _statusOrder = <TrackingStatus>[
  TrackingStatus.inProgress,
  TrackingStatus.planning,
  TrackingStatus.completed,
  TrackingStatus.paused,
  TrackingStatus.dropped,
];

/// The same glyph each status wears as a badge on a cover, so the two read as one vocabulary.
IconData? _statusIcon(TrackingStatus status) => switch (status) {
  TrackingStatus.inProgress => CupertinoIcons.play_fill,
  TrackingStatus.planning => CupertinoIcons.clock,
  TrackingStatus.completed => CupertinoIcons.checkmark,
  TrackingStatus.paused => CupertinoIcons.pause_fill,
  TrackingStatus.dropped => CupertinoIcons.xmark,
  TrackingStatus.unknown => null,
};

class EditEntrySheet extends ConsumerStatefulWidget {
  const EditEntrySheet({required this.subject, super.key});

  final EntrySubject subject;

  @override
  ConsumerState<EditEntrySheet> createState() => _EditEntrySheetState();
}

class _EditEntrySheetState extends ConsumerState<EditEntrySheet> {
  late TrackingStatus _status = widget.subject.status;
  late final TextEditingController _score = TextEditingController(
    text: scoreText(widget.subject.rating),
  );
  late final TextEditingController _progress = TextEditingController(
    text: progressText(widget.subject.progressCurrent, widget.subject.progressUnit),
  );
  late final TextEditingController _notes = TextEditingController(
    text: widget.subject.notes ?? '',
  );
  late DateTime? _startedAt = widget.subject.startedAt;
  late DateTime? _finishedAt = widget.subject.finishedAt;

  bool _busy = false;

  @override
  void dispose() {
    _score.dispose();
    _progress.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final subject = widget.subject;
    final rating = readRating(_score.text, subject);
    final progressCurrent = readProgress(_progress.text, subject);
    final id = subject.id;

    if (id == null) {
      final request = trackRequestFor(
        subject,
        status: _status,
        rating: rating,
        progressCurrent: progressCurrent,
        startedAt: _startedAt,
        finishedAt: _finishedAt,
        notes: _notes.text,
      );
      await _write(
        () => ref.read(libraryProvider.notifier).track(request),
        failureTitle: 'Could not add that',
      );
      return;
    }

    final change = entryChanges(
      subject,
      status: _status,
      rating: rating,
      progressCurrent: progressCurrent,
      startedAt: _startedAt,
      finishedAt: _finishedAt,
      notes: _notes.text,
    );
    if (change == null) {
      Navigator.of(context).pop();
      return;
    }

    await _write(
      () => ref.read(libraryProvider.notifier).edit(id, change),
      failureTitle: 'Could not save that',
    );
  }

  Future<void> _delete() => _write(
    () => ref.read(libraryProvider.notifier).remove(widget.subject.id!),
    failureTitle: 'Could not remove that',
  );

  /// Runs a write and closes the sheet once it lands. On a refusal the sheet stays open with
  /// everything still in it, so nothing typed is lost to a dropped connection.
  Future<void> _write(Future<void> Function() write, {required String failureTitle}) async {
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await write();
      if (mounted) Navigator.of(context).pop();
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() => _busy = false);
      await showCupertinoDialog<void>(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: Text(failureTitle),
          content: Text(failure.message),
          actions: <Widget>[
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  /// Turning a date on starts it at today, which is the likeliest answer and one tap on the
  /// date away from any other.
  ///
  /// Turning one off is only offered for a date not yet saved. The server reads a missing date
  /// as "unchanged", so a stored one cannot be cleared from here, and a switch that appeared to
  /// do it would be undone on the next load.
  ValueChanged<bool>? _dateSwitch(DateTime? saved, ValueChanged<DateTime?> set) {
    if (saved != null) return null;
    return (on) {
      final now = DateTime.now();
      setState(() => set(on ? DateTime(now.year, now.month, now.day) : null));
    };
  }

  Future<void> _pickDate(DateTime current, ValueChanged<DateTime?> set) => showDateWheel(
    context,
    initial: current,
    onChanged: (picked) => setState(() => set(picked)),
  );

  @override
  Widget build(BuildContext context) {
    // Held open for as long as the sheet is: a write folds its result into the library, and a
    // library nothing else is watching could be disposed while the request is still out.
    ref.listen(libraryProvider, (_, _) {});

    final entry = widget.subject;
    final minutes = entry.progressUnit == ProgressUnit.minutes;

    return GestureDetector(
      // The number pad has no return key, so tapping anywhere else is how it goes away.
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: AbsorbPointer(
        absorbing: _busy,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              NexusSpacing.md,
              NexusSpacing.md,
              NexusSpacing.md,
              NexusSpacing.xxl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: NexusSpacing.xs,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(bottom: NexusSpacing.md),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      _RoundButton(
                        icon: CupertinoIcons.xmark,
                        label: 'Close',
                        fill: _fieldFill(context),
                        iconColour: NexusColors.of(context).headingText,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      _RoundButton(
                        icon: CupertinoIcons.checkmark,
                        label: 'Save',
                        fill: NexusPalette.primary,
                        iconColour: NexusPalette.onPrimary,
                        busy: _busy,
                        onPressed: _save,
                      ),
                    ],
                  ),
                ),
                InsetCard(
                  children: <Widget>[
                    _StatusRow(
                      entry: entry,
                      status: _status,
                      onChanged: (status) => setState(() => _status = status),
                    ),
                  ],
                ),
                const _SectionLabel('Score'),
                InsetCard(
                  children: <Widget>[
                    _NumberRow(
                      controller: _score,
                      label: '/10',
                      decimal: true,
                      // Half a point, as the web's score field steps.
                      onStep: (up) => _score.text = stepText(
                        _score.text,
                        up ? 0.5 : -0.5,
                        decimals: 1,
                        limit: 10,
                      ),
                    ),
                  ],
                ),
                const _SectionLabel('Progress'),
                InsetCard(
                  children: <Widget>[
                    _NumberRow(
                      controller: _progress,
                      label: progressLabel(entry.progressUnit),
                      decimal: minutes,
                      onStep: (up) => _progress.text = stepText(
                        _progress.text,
                        up ? 1 : -1,
                        decimals: minutes ? 1 : 0,
                        limit: progressLimit(entry),
                      ),
                    ),
                  ],
                ),
                const _SectionLabel('Dates'),
                InsetCard(
                  children: <Widget>[
                    _DateRow(
                      label: 'Start date',
                      value: _startedAt,
                      onSwitched: _dateSwitch(entry.startedAt, (d) => _startedAt = d),
                      onPick: (current) => _pickDate(current, (d) => _startedAt = d),
                    ),
                    _DateRow(
                      label: 'End date',
                      value: _finishedAt,
                      onSwitched: _dateSwitch(entry.finishedAt, (d) => _finishedAt = d),
                      onPick: (current) => _pickDate(current, (d) => _finishedAt = d),
                    ),
                  ],
                ),
                const SizedBox(height: NexusSpacing.xs),
                InsetCard(children: <Widget>[_NotesField(controller: _notes)]),
                const SizedBox(height: NexusSpacing.xs),
                // Nothing to remove from a library the title is not in yet.
                if (entry.isTracked) ...<Widget>[
                  const SizedBox(height: NexusSpacing.xs),
                  InsetCard(
                    children: <Widget>[_DeleteRow(onPressed: _delete)],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The sheet's two circular controls, closing it and saving it.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.fill,
    required this.iconColour,
    required this.onPressed,
    this.busy = false,
  });

  static const double _diameter = 48;

  final IconData icon;
  final String label;
  final Color fill;
  final Color iconColour;
  final VoidCallback onPressed;

  /// Holds the circle while a write is out, so the header does not shift on save.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _diameter,
      height: _diameter,
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle, boxShadow: _buttonShadow),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Center(
            child: busy
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(iconColour),
                    ),
                  )
                : Icon(icon, size: 22, color: iconColour, semanticLabel: label),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: NexusSpacing.md, top: NexusSpacing.md),
    child: Text(
      text,
      style: NexusType.captionMd.copyWith(color: NexusColors.of(context).metaText),
    ),
  );
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.entry, required this.status, required this.onChanged});

  final EntrySubject entry;
  final TrackingStatus status;
  final ValueChanged<TrackingStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final icon = _statusIcon(status);

    return SizedBox(
      height: 52,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
        child: Row(
          spacing: NexusSpacing.sm,
          children: <Widget>[
            Expanded(
              child: Text(
                'Status',
                style: NexusType.bodyMd.copyWith(color: colours.headingText),
              ),
            ),
            PopupMenuButton<TrackingStatus>(
              initialValue: status,
              onSelected: onChanged,
              tooltip: 'Status',
              itemBuilder: (context) => <PopupMenuEntry<TrackingStatus>>[
                for (final option in _statusOrder)
                  PopupMenuItem<TrackingStatus>(
                    value: option,
                    child: Row(
                      spacing: NexusSpacing.sm,
                      children: <Widget>[
                        Icon(_statusIcon(option), size: 17, color: colours.headingText),
                        Text(
                          statusLabel(entry.mediaType, option),
                          style: NexusType.bodyMd.copyWith(color: colours.headingText),
                        ),
                      ],
                    ),
                  ),
              ],
              child: Row(
                spacing: 6,
                children: <Widget>[
                  if (icon != null) Icon(icon, size: 15, color: NexusPalette.primary),
                  Text(
                    statusLabel(entry.mediaType, status),
                    style: NexusType.bodyMd.copyWith(color: NexusPalette.primary),
                  ),
                  const Icon(
                    CupertinoIcons.chevron_up_chevron_down,
                    size: 14,
                    color: NexusPalette.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A number the reader can type or step: a field, what it counts, and a stepper.
class _NumberRow extends StatelessWidget {
  const _NumberRow({
    required this.controller,
    required this.label,
    required this.decimal,
    required this.onStep,
  });

  final TextEditingController controller;
  final String label;

  /// Whether the number can carry a fraction, which decides the keyboard it asks for.
  final bool decimal;

  /// Called with true for plus and false for minus.
  final ValueChanged<bool> onStep;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
        child: Row(
          spacing: NexusSpacing.sm,
          children: <Widget>[
            Container(
              width: 72,
              height: 36,
              padding: const EdgeInsets.only(left: NexusSpacing.sm),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: _fieldFill(context),
                border: Border.all(color: _isDark(context) ? colours.hairline : _lightFieldBorder),
                borderRadius: BorderRadius.circular(NexusRadius.md),
              ),
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.numberWithOptions(decimal: decimal),
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp(decimal ? '[0-9.,]' : '[0-9]')),
                ],
                style: NexusType.bodyMd.copyWith(color: colours.headingText),
                cursorColor: colours.link,
                decoration: InputDecoration.collapsed(
                  hintText: '0',
                  hintStyle: NexusType.bodyMd.copyWith(color: colours.metaText),
                ),
              ),
            ),
            Expanded(
              child: Text(label, style: NexusType.bodyMd.copyWith(color: colours.headingText)),
            ),
            _Stepper(onStep: onStep),
          ],
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.onStep});

  final ValueChanged<bool> onStep;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        // Apple's `tertiarySystemFill`, which iOS fills a stepper with.
        color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
        borderRadius: BorderRadius.circular(NexusRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepperHalf(icon: CupertinoIcons.minus, label: 'Decrease', onTap: () => onStep(false)),
          Container(
            width: 1,
            height: 18,
            color: _isDark(context) ? NexusColors.of(context).hairline : _lightStepperDivider,
          ),
          _StepperHalf(icon: CupertinoIcons.plus, label: 'Increase', onTap: () => onStep(true)),
        ],
      ),
    );
  }
}

class _StepperHalf extends StatelessWidget {
  const _StepperHalf({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: SizedBox(
      width: 47,
      height: 34,
      child: Icon(
        icon,
        size: 17,
        color: NexusColors.of(context).headingText,
        semanticLabel: label,
      ),
    ),
  );
}

/// A date the reader can switch on, with the chosen day under its label once it is.
class _DateRow extends StatelessWidget {
  const _DateRow({
    required this.label,
    required this.value,
    required this.onSwitched,
    required this.onPick,
  });

  final String label;
  final DateTime? value;

  /// Null when the switch cannot be moved.
  final ValueChanged<bool>? onSwitched;

  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final date = value;

    return SizedBox(
      height: date == null ? 52 : 68,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
        child: Row(
          spacing: NexusSpacing.sm,
          children: <Widget>[
            Expanded(
              child: GestureDetector(
                onTap: date == null ? null : () => onPick(date),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: <Widget>[
                    Text(label, style: NexusType.bodyMd.copyWith(color: colours.headingText)),
                    if (date != null)
                      Text(
                        shortDate(date),
                        style: NexusType.bodySm.copyWith(color: NexusPalette.primary),
                      ),
                  ],
                ),
              ),
            ),
            Switch.adaptive(value: date != null, onChanged: onSwitched),
          ],
        ),
      ),
    );
  }
}

class _NotesField extends StatelessWidget {
  const _NotesField({required this.controller});

  /// The server's own limit on a note.
  static const int _maxLength = 5000;

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TextField(
          controller: controller,
          minLines: 1,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: <TextInputFormatter>[
            LengthLimitingTextInputFormatter(_maxLength),
          ],
          style: NexusType.bodyMd.copyWith(color: colours.headingText),
          cursorColor: colours.link,
          decoration: InputDecoration(
            hintText: 'Notes',
            hintStyle: NexusType.bodyMd.copyWith(color: colours.metaText),
            border: InputBorder.none,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: NexusSpacing.md,
              vertical: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _DeleteRow extends StatelessWidget {
  const _DeleteRow({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onPressed,
    child: SizedBox(
      height: 52,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Delete',
            style: NexusType.bodyMd.copyWith(color: NexusPalette.warning),
          ),
        ),
      ),
    ),
  );
}
