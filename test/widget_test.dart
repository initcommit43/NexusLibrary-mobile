import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/app.dart';
import 'package:nexus_library/src/features/settings/application/theme_choice.dart';
import 'package:nexus_library/src/routing/splash_screen.dart';

class _FixedThemeChoice extends ThemeChoice {
  _FixedThemeChoice(this.mode);

  final ThemeMode mode;

  @override
  Future<ThemeMode> build() async => mode;
}

void main() {
  testWidgets('app boots into the router with nothing overridden', (tester) async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});

    await tester.pumpWidget(const ProviderScope(child: NexusLibraryApp()));
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });

  Future<SystemUiOverlayStyle> statusBarFor(WidgetTester tester, ThemeMode mode) async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [themeChoiceProvider.overrideWith(() => _FixedThemeChoice(mode))],
        child: const NexusLibraryApp(),
      ),
    );
    await tester.pumpAndSettle();
    return tester
        .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
        )
        .value;
  }

  testWidgets('the status bar draws light glyphs when the app is dark', (tester) async {
    expect(await statusBarFor(tester, ThemeMode.dark), SystemUiOverlayStyle.light);
  });

  testWidgets('the status bar draws dark glyphs when the app is light', (tester) async {
    expect(await statusBarFor(tester, ThemeMode.light), SystemUiOverlayStyle.dark);
  });
}
