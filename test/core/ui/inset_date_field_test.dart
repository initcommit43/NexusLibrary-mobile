import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/inset_date_field.dart';

void main() {
  Future<Color?> pillFill(WidgetTester tester, ThemeData theme) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: InsetDateField(
            label: 'Date of birth',
            value: DateTime(2000, 9, 14),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    final pill = tester.widget<Container>(
      find.ancestor(of: find.text('Sep 14, 2000'), matching: find.byType(Container)).first,
    );
    return (pill.decoration! as BoxDecoration).color;
  }

  testWidgets('the date pill takes the light tertiary fill on a light theme', (tester) async {
    expect(await pillFill(tester, NexusTheme.light()), const Color.fromRGBO(118, 118, 128, 0.12));
  });

  testWidgets('the date pill takes the dark tertiary fill on a dark theme', (tester) async {
    expect(await pillFill(tester, NexusTheme.dark()), const Color.fromRGBO(118, 118, 128, 0.24));
  });
}
