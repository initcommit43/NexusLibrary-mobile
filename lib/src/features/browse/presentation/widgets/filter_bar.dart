import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../catalog/domain/discover_filters.dart';
import '../../../catalog/domain/filter_field.dart';
import '../../domain/browse_layout.dart';
import 'option_sheet.dart';

/// The controls above a browse page, built from whatever the media type's adapter declared.
///
/// Nothing here knows about seasons or genres: it lays out fields and hands back the values
/// chosen for each, so a module gains a filter by declaring one in its adapter.
class FilterBar extends StatelessWidget {
  const FilterBar({
    required this.fields,
    required this.filters,
    required this.onChanged,
    super.key,
  });

  final List<FilterField> fields;
  final DiscoverFilters filters;
  final void Function(String fieldId, List<String> chosen) onChanged;

  Widget _control(FilterField field) => _FilterControl(
    field: field,
    chosen: filters.chosen(field.id),
    onChanged: (chosen) => onChanged(field.id, chosen),
  );

  @override
  Widget build(BuildContext context) {
    final rows = filterRows(fields);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < rows.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: NexusSpacing.sm),
          // A row of one fills the width, a row of two shares it. Nothing is left half-empty.
          Row(
            children: <Widget>[
              for (var j = 0; j < rows[i].length; j++) ...<Widget>[
                if (j > 0) const SizedBox(width: NexusSpacing.sm),
                Expanded(child: _control(rows[i][j])),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _FilterControl extends StatelessWidget {
  const _FilterControl({required this.field, required this.chosen, required this.onChanged});

  final FilterField field;
  final List<String> chosen;
  final ValueChanged<List<String>> onChanged;

  Future<void> _open(BuildContext context) async {
    final picked = await showOptionSheet(context, field: field, chosen: chosen);
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    // What is chosen, in the words it was chosen by rather than the values it is sent as.
    final labels = <String>[
      for (final value in chosen)
        field.options.where((option) => option.value == value).firstOrNull?.label ?? value,
    ];

    return GestureDetector(
      onTap: () => _open(context),
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 52,
        padding: const EdgeInsets.only(left: NexusSpacing.md, right: 14),
        decoration: BoxDecoration(
          color: colours.cardSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colours.hairline),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                labels.isEmpty ? field.label : labels.join(', '),
                style: NexusType.bodySm.copyWith(
                  color: labels.isEmpty ? colours.metaText : colours.headingText,
                  height: 1.25,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: NexusSpacing.xs),
            Icon(CupertinoIcons.chevron_down, size: 14, color: colours.metaText),
          ],
        ),
      ),
    );
  }
}
