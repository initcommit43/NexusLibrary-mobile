import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../catalog/domain/discover_filters.dart';
import '../../../catalog/domain/filter_field.dart';

/// The card of controls above the results: what is being searched, and how it is narrowed.
///
/// Which controls exist is the server's answer, not this screen's — the same list the browse
/// bar is built from. A module that has no season shows no season, and a field added to an
/// adapter later appears here without a change on this side.
class SearchOptions extends StatelessWidget {
  const SearchOptions({
    required this.typeLabel,
    required this.onTypePressed,
    required this.fields,
    required this.filters,
    required this.onFieldPressed,
    required this.open,
    required this.onOpenChanged,
    required this.onReset,
    super.key,
  });

  /// What the reader is searching — the media type, in the module's own words.
  final String typeLabel;
  final VoidCallback onTypePressed;

  /// Everything the adapter published, including the text field the screen draws elsewhere.
  final List<FilterField> fields;
  final DiscoverFilters filters;
  final void Function(FilterField field) onFieldPressed;

  /// Whether the narrowing controls are shown. Closed, the card is two rows and a way in.
  final bool open;
  final ValueChanged<bool> onOpenChanged;
  final VoidCallback onReset;

  /// The controls worth drawing: the text field is the search box itself, and a kind this
  /// build does not know is left off rather than drawn as something it may not be.
  List<FilterField> get _controls => <FilterField>[
    for (final field in fields)
      if (field.kind == FilterKind.select || field.kind == FilterKind.multi) field,
  ];

  String _summary(FilterField field) {
    final chosen = filters.chosen(field.id);
    if (chosen.isEmpty) return 'None';
    if (chosen.length > 1) return '${chosen.length} chosen';
    for (final option in field.options) {
      if (option.value == chosen.first) return option.label;
    }
    return chosen.first;
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final controls = _controls;

    final rows = <Widget>[
      _Row(
        label: 'Search type',
        value: typeLabel,
        trailing: _Trailing.stepper,
        onPressed: onTypePressed,
      ),
      if (open) ...<Widget>[
        for (final field in controls)
          _Row(
            label: field.label,
            value: _summary(field),
            trailing: _Trailing.chevron,
            onPressed: () => onFieldPressed(field),
          ),
        if (filters.isNarrowed)
          _Row(label: 'Reset', tone: NexusPalette.warning, onPressed: onReset),
        _Row(label: 'Hide filters', tone: NexusPalette.primary, onPressed: () => onOpenChanged(false)),
      ] else
        _Row(label: 'More filters', tone: NexusPalette.primary, onPressed: () => onOpenChanged(true)),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colours.cardSurface,
        borderRadius: BorderRadius.circular(NexusRadius.lg),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (var i = 0; i < rows.length; i++) ...<Widget>[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
                child: Divider(height: 1, thickness: 1, color: colours.hairline),
              ),
            rows[i],
          ],
        ],
      ),
    );
  }
}

enum _Trailing { none, stepper, chevron }

/// One 52-high row, as every grouped card in the app draws them.
class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.onPressed,
    this.value,
    this.tone,
    this.trailing = _Trailing.none,
  });

  final String label;
  final VoidCallback onPressed;
  final String? value;

  /// Set where the row is an action rather than a setting, which colours its label.
  final Color? tone;
  final _Trailing trailing;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final chosen = value;

    return InkWell(
      onTap: onPressed,
      child: SizedBox(
        height: 52,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: NexusType.bodyMd.copyWith(color: tone ?? colours.headingText),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (chosen != null)
                Text(chosen, style: NexusType.bodyMd.copyWith(color: NexusPalette.primary)),
              if (trailing == _Trailing.stepper) ...<Widget>[
                const SizedBox(width: 6),
                const Icon(CupertinoIcons.chevron_up_chevron_down, size: 15, color: NexusPalette.primary),
              ] else if (trailing == _Trailing.chevron) ...<Widget>[
                const SizedBox(width: 6),
                Icon(CupertinoIcons.chevron_forward, size: 15, color: colours.metaText),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
