import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/document_body.dart';

void main() {
  Future<void> pump(WidgetTester tester, String markdown) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: NexusTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(child: DocumentBody(markdown: markdown)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('keeps a wrapped paragraph as one paragraph', (tester) async {
    // The source wraps its prose, and a line break inside a sentence is not a break in it.
    await pump(tester, 'The first line\nand its continuation.');

    expect(find.text('The first line and its continuation.'), findsOneWidget);
  });

  testWidgets('separates paragraphs on a blank line', (tester) async {
    await pump(tester, 'One.\n\nTwo.');

    expect(find.text('One.'), findsOneWidget);
    expect(find.text('Two.'), findsOneWidget);
  });

  testWidgets('reads both heading levels', (tester) async {
    await pump(tester, '## Who is responsible\n\n### Your account\n\nWords.');

    expect(find.text('Who is responsible'), findsOneWidget);
    expect(find.text('Your account'), findsOneWidget);
  });

  testWidgets('draws each list item on its own', (tester) async {
    await pump(tester, '- first\n- second\n- third');

    expect(find.textContaining('first'), findsOneWidget);
    expect(find.textContaining('second'), findsOneWidget);
    expect(find.textContaining('third'), findsOneWidget);
  });

  testWidgets('keeps the label of a link and drops the path', (tester) async {
    await pump(tester, 'See the [Privacy Policy](/privacy) for more.');

    expect(find.textContaining('See the Privacy Policy for more.'), findsOneWidget);
    expect(find.textContaining('/privacy'), findsNothing);
  });

  testWidgets('keeps inline code as its own words', (tester) async {
    await pump(tester, 'The cookie `nexus_refresh` keeps you signed in.');

    expect(
      find.textContaining('The cookie nexus_refresh keeps you signed in.'),
      findsOneWidget,
    );
  });

  testWidgets('renders nothing for an empty document rather than throwing', (tester) async {
    await pump(tester, '');

    expect(find.byType(DocumentBody), findsOneWidget);
  });
}
