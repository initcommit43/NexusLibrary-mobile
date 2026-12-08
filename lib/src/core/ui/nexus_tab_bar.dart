import 'dart:ui' show ImageFilter;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../theme/nexus_colors.dart';
import '../theme/nexus_palette.dart';
import '../theme/nexus_spacing.dart';
import '../theme/nexus_type.dart';

/// One destination in the tab bar.
class NexusTab {
  const NexusTab({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// The floating bar the app's four destinations live on.
///
/// Two shapes rather than one: the destinations share a capsule, and search sits apart in a
/// circle of its own. Search is not a place in the app the way the others are — it is
/// something you do and come back from — and the design says so by not putting it in the row.
///
/// The glass is approximated with a blur behind a translucent fill. iOS renders that material
/// itself and Flutter draws its own widgets, so this reads as the same control without being
/// it.
class NexusTabBar extends StatelessWidget {
  const NexusTabBar({
    required this.tabs,
    required this.current,
    required this.onSelected,
    this.onSearch,
    super.key,
  });

  /// The bar and the search button both stand this tall.
  static const double height = 54;

  /// What the bar occupies once its inset from the bottom is counted, so a scrolling screen
  /// can leave room for it.
  static const double reservedHeight = height + NexusSpacing.md * 2;

  final List<NexusTab> tabs;
  final int current;
  final ValueChanged<int> onSelected;
  final VoidCallback? onSearch;

  /// The gap under the bar: the system's inset where there is one, otherwise the bar's own.
  ///
  /// The larger of the two rather than both. A home indicator already keeps the bar clear of
  /// the edge, and adding a margin on top of it floated the bar well above where a thumb
  /// rests.
  static double bottomGap(BuildContext context) =>
      MediaQuery.viewPaddingOf(context).bottom.clamp(NexusSpacing.md, double.infinity);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        NexusSpacing.md,
        0,
        NexusSpacing.md,
        bottomGap(context),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _Glass(
              radius: NexusRadius.full,
              child: SizedBox(
                height: height,
                child: Row(
                  children: <Widget>[
                    for (var index = 0; index < tabs.length; index++)
                      Expanded(
                        child: _Destination(
                          tab: tabs[index],
                          selected: index == current,
                          onPressed: () => onSelected(index),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: NexusSpacing.sm),
          _Glass(
            radius: NexusRadius.full,
            child: SizedBox(
              width: height,
              height: height,
              child: _Search(onPressed: onSearch),
            ),
          ),
        ],
      ),
    );
  }
}

class _Glass extends StatelessWidget {
  const _Glass({required this.child, required this.radius});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colours.cardSurface.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: colours.hairline),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.tab,
    required this.selected,
    required this.onPressed,
  });

  final NexusTab tab;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final colour = selected ? NexusPalette.primary : colours.metaText;

    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(tab.icon, size: 24, color: colour),
          const SizedBox(height: 2),
          Text(tab.label, style: NexusType.captionSm.copyWith(color: colour)),
        ],
      ),
    );
  }
}

class _Search extends StatelessWidget {
  const _Search({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: Icon(CupertinoIcons.search, size: 22, color: colours.headingText),
    );
  }
}
