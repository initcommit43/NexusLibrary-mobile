import 'package:flutter/cupertino.dart' show CupertinoColors, CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../../core/ui/poster_card.dart';
import '../../../catalog/domain/media_facts.dart';
import 'detail_section.dart';

/// The rule the design draws above and below the stats strip: 8% black rather than the hairline
/// token, which disappears against the page colour.
const Color _stripRule = Color.fromRGBO(0, 0, 0, 0.08);

/// The band across the top: the source's banner where it has one, the card surface where not.
class DetailBanner extends StatelessWidget {
  const DetailBanner({this.image, super.key});

  static const double height = 96;

  final String? image;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: double.infinity,
    color: NexusColors.of(context).cardSurface,
    child: image == null
        ? null
        : Image.network(
            image!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => const SizedBox.shrink(),
          ),
  );
}

/// Cover, title, format, and where the reader has it.
class DetailHero extends StatelessWidget {
  const DetailHero({
    required this.title,
    this.coverUrl,
    this.format,
    this.statusLabel,
    this.onStatusPressed,
    super.key,
  });

  final String title;
  final String? coverUrl;
  final String? format;

  /// What the reader's entry says, or null while they are not tracking the title.
  final String? statusLabel;
  final VoidCallback? onStatusPressed;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: NexusSpacing.screenMargin,
        vertical: NexusSpacing.lg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          PosterCover(coverUrl: coverUrl, width: 118, height: 164, showStatusMenu: false),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: NexusType.displayMd.copyWith(
                    color: colours.headingText,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                if (format != null) ...<Widget>[
                  const SizedBox(height: NexusSpacing.xs),
                  Text(
                    format!,
                    style: NexusType.bodySm.copyWith(color: colours.metaText, height: 1.2),
                  ),
                ],
                if (statusLabel != null) ...<Widget>[
                  const SizedBox(height: NexusSpacing.sm),
                  _StatusButton(label: statusLabel!, onPressed: onStatusPressed),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(NexusRadius.full);

    return Material(
      color: NexusPalette.primary,
      borderRadius: radius,
      child: InkWell(
        onTap: onPressed,
        borderRadius: radius,
        child: Container(
          height: 40,
          padding: const EdgeInsets.only(left: NexusSpacing.md, right: 18),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(CupertinoIcons.square_pencil, size: 18, color: NexusPalette.onPrimary),
              const SizedBox(width: NexusSpacing.xs),
              Text(
                label,
                style: NexusType.bodySm.copyWith(
                  color: NexusPalette.onPrimary,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The figures under the hero, in one row that scrolls sideways rather than wrapping.
class StatsStrip extends StatelessWidget {
  const StatsStrip({required this.stats, super.key});

  final List<HeadlineStat> stats;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Container(
      decoration: const BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: _stripRule)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: SingleChildScrollView(
        key: const Key('stats-strip'),
        scrollDirection: Axis.horizontal,
        child: Row(
          children: <Widget>[
            for (final (index, stat) in stats.indexed) ...<Widget>[
              if (index > 0) Container(width: 1, height: 36, color: _stripRule),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: <Widget>[
                    Text(
                      stat.label.toUpperCase(),
                      style: NexusType.captionSm.copyWith(
                        color: colours.metaText,
                        letterSpacing: 0.5,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      stat.value,
                      style: NexusType.headingMd.copyWith(color: colours.headingText, height: 1.2),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The synopsis, held to three lines until the reader asks for the rest.
class DetailSynopsis extends StatefulWidget {
  const DetailSynopsis({required this.text, super.key});

  static const int closedLines = 3;

  final String text;

  @override
  State<DetailSynopsis> createState() => _DetailSynopsisState();
}

class _DetailSynopsisState extends State<DetailSynopsis> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final style = NexusType.bodySm.copyWith(color: NexusColors.of(context).headingText);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        NexusSpacing.screenMargin,
        20,
        NexusSpacing.screenMargin,
        NexusSpacing.lg,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Measured rather than guessed from the length, so a short synopsis never offers
          // "Show more" with nothing more to show.
          final painter = TextPainter(
            text: TextSpan(text: widget.text, style: style),
            maxLines: DetailSynopsis.closedLines,
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: constraints.maxWidth);
          final cut = !_open && painter.didExceedMaxLines;
          painter.dispose();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                widget.text,
                style: style,
                maxLines: _open ? null : DetailSynopsis.closedLines,
                overflow: _open ? null : TextOverflow.ellipsis,
              ),
              if (cut) ...<Widget>[
                const SizedBox(height: NexusSpacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: DetailLink(label: 'Show more', onTap: () => setState(() => _open = true)),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// What the page is showing below the switch.
enum DetailTab { info, people, related, stats, achievements }

/// The tabs a title actually has something behind.
///
/// A tab that opens onto nothing is worse than a missing one: it invites a tap and answers
/// with a blank page. Info is always there, because every title has a synopsis and a fact or
/// two; the other three come and go with the source. A book has no relations and no
/// recommendations, and a film has neither rankings nor a distribution, so each of them would
/// otherwise carry a dead tab.
List<DetailTab> detailTabsFor({
  required bool hasPeople,
  required bool hasRelated,
  required bool hasStats,
  bool hasAchievements = false,
}) => <DetailTab>[
  DetailTab.info,
  if (hasPeople) DetailTab.people,
  if (hasRelated) DetailTab.related,
  if (hasStats) DetailTab.stats,
  if (hasAchievements) DetailTab.achievements,
];

/// Four tabs and, last, the way into the edit sheet — which opens over the page rather than
/// becoming a fifth tab, so it never takes the selection.
class SectionSwitch extends StatelessWidget {
  const SectionSwitch({
    required this.tabs,
    required this.selected,
    required this.onSelected,
    required this.onEdit,
    super.key,
  });

  /// The tabs this title has, from [detailTabsFor]. Never empty: Info is always among them.
  final List<DetailTab> tabs;

  final DetailTab selected;
  final ValueChanged<DetailTab> onSelected;
  final VoidCallback onEdit;

  static const Map<DetailTab, IconData> _icons = <DetailTab, IconData>{
    DetailTab.info: CupertinoIcons.info_circle,
    DetailTab.people: CupertinoIcons.person,
    DetailTab.related: CupertinoIcons.shuffle,
    DetailTab.stats: CupertinoIcons.percent,
    // SF Pro carries no trophy or medal, so a star stands in for one.
    DetailTab.achievements: CupertinoIcons.star,
  };

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    Widget segment({
      required Key key,
      required IconData icon,
      required bool on,
      required VoidCallback onTap,
    }) => Expanded(
      child: GestureDetector(
        key: key,
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: on
              ? BoxDecoration(
                  color: colours.cardSurface,
                  borderRadius: BorderRadius.circular(NexusRadius.full),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.08),
                      offset: Offset(0, 1),
                      blurRadius: 3,
                    ),
                  ],
                )
              : null,
          child: Icon(icon, size: 18, color: colours.headingText),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        NexusSpacing.screenMargin,
        0,
        NexusSpacing.screenMargin,
        NexusSpacing.xs,
      ),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          // The iOS tertiary fill the design draws the track in.
          color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
          borderRadius: BorderRadius.circular(NexusRadius.full),
        ),
        child: Row(
          children: <Widget>[
            for (final tab in tabs)
              segment(
                key: ValueKey<DetailTab>(tab),
                icon: _icons[tab]!,
                on: tab == selected,
                onTap: () => onSelected(tab),
              ),
            segment(
              key: const Key('edit-segment'),
              icon: CupertinoIcons.square_pencil,
              on: false,
              onTap: onEdit,
            ),
          ],
        ),
      ),
    );
  }
}
