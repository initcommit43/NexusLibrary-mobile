import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/ui/nexus_tab_bar.dart';
import 'detail_routes.dart';

/// The four destinations, and the bar that floats over them.
///
/// An indexed stack rather than a rebuild per tab: each destination keeps its own scroll
/// position and its own history, so coming back to the library lands where it was left rather
/// than at the top.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  static const List<NexusTab> tabs = <NexusTab>[
    NexusTab(icon: CupertinoIcons.house_fill, label: 'Home'),
    NexusTab(icon: CupertinoIcons.book_fill, label: 'Library'),
    NexusTab(icon: CupertinoIcons.compass_fill, label: 'Browse'),
    NexusTab(icon: CupertinoIcons.person_fill, label: 'Profile'),
  ];

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The bar sits over the content rather than beside it, so a list scrolls under the
      // glass instead of stopping short of it. Each screen leaves its own room at the foot.
      body: Stack(
        children: <Widget>[
          navigationShell,
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            // No SafeArea: the bar measures the bottom inset itself, so the system's gap and
            // its own are not stacked.
            child: NexusTabBar(
              tabs: tabs,
              current: navigationShell.currentIndex,
              // Tapping the tab already on screen returns it to its first route, which is
              // what iOS does and what a reader deep in a stack expects.
              onSelected: (index) => navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              ),
              onSearch: () => openSearch(context),
            ),
          ),
        ],
      ),
    );
  }
}
