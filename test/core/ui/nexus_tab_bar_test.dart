import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/nexus_tab_bar.dart';

void main() {
  /// How far the bar's foot sits above the bottom of the screen.
  Future<double> gapUnderBar(WidgetTester tester, {required double inset}) async {
    tester.view.viewPadding = FakeViewPadding(bottom: inset * tester.view.devicePixelRatio);
    addTearDown(tester.view.resetViewPadding);

    await tester.pumpWidget(
      MaterialApp(
        theme: NexusTheme.light(),
        home: Scaffold(
          body: Stack(
            children: <Widget>[
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: NexusTabBar(
                  tabs: const <NexusTab>[
                    NexusTab(icon: CupertinoIcons.house_fill, label: 'Home'),
                    NexusTab(icon: CupertinoIcons.person_fill, label: 'Profile'),
                  ],
                  current: 0,
                  onSelected: (_) {},
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final screen = tester.getSize(find.byType(Scaffold)).height;
    final bar = tester.getRect(
      find.ancestor(of: find.text('Home'), matching: find.byType(SizedBox)).last,
    );
    return screen - bar.bottom;
  }

  testWidgets('a home indicator is the whole gap, not added to the bar margin', (tester) async {
    expect(await gapUnderBar(tester, inset: 34), 34);
  });

  testWidgets('with no inset the bar keeps its own margin off the edge', (tester) async {
    expect(await gapUnderBar(tester, inset: 0), 16);
  });
}
