import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/domain/source.dart';
import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../../core/ui/inset_card.dart';
import '../../../../routing/detail_routes.dart';
import '../../../catalog/domain/detail_view.dart';
import '../../../catalog/domain/media_facts.dart';
import 'detail_section.dart';

/// The Info tab: the facts, the tags, the trailer and the links out.
class InfoTab extends StatelessWidget {
  const InfoTab({required this.source, required this.facts, required this.view, super.key});

  final Source source;
  final List<InfoFact> facts;
  final MediaDetailView view;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (facts.isNotEmpty)
          DetailSection(
            title: 'Information',
            child: InsetCard(
              children: <Widget>[
                for (final fact in facts)
                  FactRow(key: ValueKey<String>(fact.label), fact: fact, source: source),
              ],
            ),
          ),
        if (view.tags.isNotEmpty) TagsSection(tags: view.tags),
        if (view.trailer != null) _Trailer(trailer: view.trailer!),
        if (view.links.isNotEmpty)
          DetailSection(
            title: 'External links',
            child: Wrap(
              spacing: NexusSpacing.xs,
              runSpacing: NexusSpacing.xs,
              children: <Widget>[
                for (final link in view.links)
                  DetailChip(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Text(
                      linkLabel(link),
                      style: NexusType.bodySm.copyWith(
                        color: NexusColors.of(context).headingText,
                        height: 1.2,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One Information row. A list or a title opens in place to show all of itself, one value to a
/// line; a studio among them leads to its own page.
class FactRow extends StatefulWidget {
  const FactRow({required this.fact, required this.source, super.key});

  static const double closedHeight = 52;

  final InfoFact fact;
  final Source source;

  @override
  State<FactRow> createState() => _FactRowState();
}

class _FactRowState extends State<FactRow> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final fact = widget.fact;
    final label = NexusType.bodyMd.copyWith(color: colours.metaText, height: 1.2);
    final value = NexusType.bodyMd.copyWith(color: colours.headingText, height: 1.2);
    final chevron = Icon(
      _open ? CupertinoIcons.chevron_up : CupertinoIcons.chevron_down,
      size: 14,
      color: colours.metaText,
    );

    if (_open) {
      return GestureDetector(
        onTap: () => setState(() => _open = false),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.all(NexusSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(fact.label, style: label),
                  chevron,
                ],
              ),
              for (final item in fact.values) ...<Widget>[
                const SizedBox(height: 14),
                if (item.studioId != null)
                  GestureDetector(
                    onTap: () =>
                        openStudio(context, source: widget.source, studioId: item.studioId!),
                    behavior: HitTestBehavior.opaque,
                    child: Text(item.label, style: value.copyWith(color: NexusPalette.primary)),
                  )
                else
                  Text(item.label, style: value),
              ],
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: fact.expandable ? () => setState(() => _open = true) : null,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: FactRow.closedHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
          child: Row(
            children: <Widget>[
              Text(fact.label, style: label),
              const SizedBox(width: NexusSpacing.md),
              Expanded(
                child: Text(
                  fact.summary,
                  style: value,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (fact.expandable) ...<Widget>[const SizedBox(width: NexusSpacing.md), chevron],
            ],
          ),
        ),
      ),
    );
  }
}

/// The tags, with spoilers held back and the list cut short until asked for.
class TagsSection extends StatefulWidget {
  const TagsSection({required this.tags, super.key});

  /// Ten, which is what the design lays out before "Show more".
  static const int shortList = 10;

  final List<MediaTag> tags;

  @override
  State<TagsSection> createState() => _TagsSectionState();
}

class _TagsSectionState extends State<TagsSection> {
  bool _spoilers = false;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final hasSpoilers = widget.tags.any((tag) => tag.spoiler);
    final shown = widget.tags.where((tag) => _spoilers || !tag.spoiler).toList();
    final cut = !_all && shown.length > TagsSection.shortList;

    return DetailSection(
      title: 'Tags',
      trailing: hasSpoilers && !_spoilers
          ? DetailLink(label: 'Show spoilers', onTap: () => setState(() => _spoilers = true))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: NexusSpacing.xs,
            runSpacing: NexusSpacing.xs,
            children: <Widget>[
              for (final tag in cut ? shown.take(TagsSection.shortList) : shown)
                DetailChip(
                  padding: const EdgeInsets.symmetric(
                    horizontal: NexusSpacing.sm,
                    vertical: NexusSpacing.xs,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // Only AniList weighs its tags; an unweighted one shows no percentage.
                      if (tag.rank > 0) ...<Widget>[
                        Text(
                          '${tag.rank}%',
                          style: NexusType.bodySm.copyWith(
                            color: colours.metaText,
                            fontWeight: FontWeight.w500,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        tag.name,
                        style: NexusType.bodySm.copyWith(color: colours.headingText, height: 1.2),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (cut) ...<Widget>[
            const SizedBox(height: NexusSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: DetailLink(label: 'Show more', onTap: () => setState(() => _all = true)),
            ),
          ],
        ],
      ),
    );
  }
}

/// The trailer's still with a play mark over it.
class _Trailer extends StatelessWidget {
  const _Trailer({required this.trailer});

  final MediaTrailer trailer;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final radius = BorderRadius.circular(NexusSpacing.sm);

    return DetailSection(
      title: 'Trailer',
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: 240,
          height: 135,
          decoration: BoxDecoration(
            color: colours.cardSurface,
            borderRadius: radius,
            border: Border.all(color: colours.hairline),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                if (trailer.thumbnail != null)
                  Image.network(
                    trailer.thumbnail!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => const SizedBox.shrink(),
                  ),
                Center(
                  child: Container(
                    width: 56,
                    height: 56,
                    padding: const EdgeInsets.only(left: 3),
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color.fromRGBO(0, 0, 0, 0.55),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      CupertinoIcons.play_fill,
                      size: 24,
                      color: NexusPalette.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
