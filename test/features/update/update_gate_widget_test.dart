import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/app.dart';
import 'package:nexus_library/src/features/update/application/build_support.dart';

Future<void> launch(WidgetTester tester, {required Future<bool> Function() supported}) async {
  FlutterSecureStorage.setMockInitialValues(<String, String>{});

  final container = ProviderContainer(
    overrides: [buildIsSupportedProvider.overrideWith((ref) => supported())],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const NexusLibraryApp()),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('covers everything when the deployment has dropped this build', (tester) async {
    await launch(tester, supported: () async => false);

    expect(find.text('Update required'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
  });

  testWidgets('stays out of the way when the build is current', (tester) async {
    await launch(tester, supported: () async => true);

    expect(find.text('Update required'), findsNothing);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('does not hold the app up while the check is unanswered', (tester) async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    final container = ProviderContainer(
      overrides: [
        // Never answers, which is what a request into a tunnel looks like.
        buildIsSupportedProvider.overrideWith((ref) => Completer<bool>().future),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const NexusLibraryApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
  });
}
