import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../../core/ui/inset_card.dart';
import '../../../catalog/domain/filter_field.dart';
import '../../domain/browse_layout.dart';
import 'search_capsule.dart';

/// Opens the picker for one control and answers with the values chosen, or null when the
/// reader walked away from it.
///
/// Nothing is applied until Done — or, for a single select, until a row is tapped — so
/// dragging the sheet away leaves the page as it was.
Future<List<String>?> showOptionSheet(
  BuildContext context, {
  required FilterField field,
  required List<String> chosen,
}) => showModalBottomSheet<List<String>>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  builder: (context) => OptionSheet(field: field, chosen: chosen),
);

class OptionSheet extends StatefulWidget {
  const OptionSheet({required this.field, required this.chosen, super.key});

  final FilterField field;
  final List<String> chosen;

  @override
  State<OptionSheet> createState() => _OptionSheetState();
}

class _OptionSheetState extends State<OptionSheet> {
  /// The design draws the sheet 754pt tall on an 874pt screen.
  static const double _heightFactor = 754 / 874;

  /// How many options make a list worth searching rather than reading — the web's threshold.
  /// Four seasons under a search field would be a field with nothing to find.
  static const int _searchableFrom = 12;

  final TextEditingController _typed = TextEditingController();
  late final List<String> _picked = List<String>.of(widget.chosen);

  bool get _multiple => widget.field.kind == FilterKind.multi;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _toggle(String value) {
    if (!_multiple) {
      Navigator.of(context).pop(<String>[value]);
      return;
    }
    // Kept in the order picked, which is the order the web sends them in.
    setState(() => _picked.contains(value) ? _picked.remove(value) : _picked.add(value));
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final term = _typed.text.trim().toLowerCase();
    final offered = term.isEmpty
        ? widget.field.options
        : widget.field.options
              .where((option) => option.label.toLowerCase().contains(term))
              .toList();
    final sections = optionSections(offered);

    return FractionallySizedBox(
      heightFactor: _heightFactor,
      alignment: Alignment.bottomCenter,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colours.pageSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            NexusSpacing.screenMargin,
            NexusSpacing.xs,
            NexusSpacing.screenMargin,
            0,
          ),
          child: Column(
            children: <Widget>[
              Container(
                width: 36,
                height: 5,
                decoration: BoxDecoration(
                  color: colours.disabledText,
                  borderRadius: BorderRadius.circular(NexusRadius.full),
                ),
              ),
              const SizedBox(height: NexusSpacing.md),
              SizedBox(
                height: 44,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _HeaderAction(
                      label: 'Clear',
                      strong: false,
                      onPressed: () => setState(_picked.clear),
                    ),
                    Flexible(
                      child: Text(
                        widget.field.label,
                        style: NexusType.headingMd.copyWith(color: colours.headingText),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    _HeaderAction(
                      label: 'Done',
                      strong: true,
                      onPressed: () => Navigator.of(context).pop(List<String>.of(_picked)),
                    ),
                  ],
                ),
              ),
              if (widget.field.options.length > _searchableFrom) ...<Widget>[
                const SizedBox(height: NexusSpacing.md),
                SearchCapsule(
                  controller: _typed,
                  hint: 'Search ${widget.field.label.toLowerCase()}',
                  onChanged: (_) => setState(() {}),
                ),
              ],
              const SizedBox(height: NexusSpacing.md),
              Expanded(
                child: sections.isEmpty
                    ? Text(
                        'Nothing by that name',
                        style: NexusType.bodySm.copyWith(color: colours.metaText),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 34),
                        itemCount: sections.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: NexusSpacing.md),
                        itemBuilder: (context, index) =>
                            _Section(section: sections[index], picked: _picked, onToggle: _toggle),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({required this.label, required this.strong, required this.onPressed});

  final String label;
  final bool strong;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onPressed,
    behavior: HitTestBehavior.opaque,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: NexusSpacing.minimumTapTarget),
      child: Center(
        child: Text(
          label,
          style: NexusType.bodyMd.copyWith(
            color: NexusPalette.primary,
            fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
            height: 1,
            letterSpacing: 0,
          ),
        ),
      ),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.section, required this.picked, required this.onToggle});

  final OptionSection section;
  final List<String> picked;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (section.heading != null) ...<Widget>[
          Text(
            section.heading!,
            style: NexusType.captionMd.copyWith(color: colours.metaText, height: 1.25),
          ),
          const SizedBox(height: NexusSpacing.xs),
        ],
        InsetCard(
          children: <Widget>[
            for (final option in section.options)
              _OptionRow(
                option: option,
                on: picked.contains(option.value),
                onPressed: () => onToggle(option.value),
              ),
          ],
        ),
      ],
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.option, required this.on, required this.onPressed});

  final FilterOption option;
  final bool on;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: 52,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  option.label,
                  style: NexusType.bodyMd.copyWith(color: colours.headingText, height: 1.25),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (on) const Icon(CupertinoIcons.checkmark, size: 17, color: NexusPalette.primary),
            ],
          ),
        ),
      ),
    );
  }
}
