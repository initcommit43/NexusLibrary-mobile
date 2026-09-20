import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/app.dart';
import 'package:nexus_library/src/routing/splash_screen.dart';

void main() {
  testWidgets('app boots into the router with nothing overridden', (tester) async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});

    await tester.pumpWidget(const ProviderScope(child: NexusLibraryApp()));
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });
}
