import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/features/settings/data/theme_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(
    () => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty(),
  );

  test('reads nothing before a choice has been made', () async {
    expect(await ThemeStore().read(), isNull);
  });

  test('reads back a chosen mode', () async {
    final store = ThemeStore();

    await store.write(ThemeMode.dark);

    expect(await store.read(), ThemeMode.dark);
  });

  test('a later choice replaces the one before it', () async {
    final store = ThemeStore();
    await store.write(ThemeMode.dark);

    await store.write(ThemeMode.light);

    expect(await store.read(), ThemeMode.light);
  });

  test('going back to the system theme is stored as no choice at all', () async {
    final store = ThemeStore();
    await store.write(ThemeMode.dark);

    await store.write(ThemeMode.system);

    expect(await store.read(), isNull);
  });

  test('a value this build does not recognise reads as no choice', () async {
    await SharedPreferencesAsync().setString('nexus.theme', 'sepia');

    expect(await ThemeStore().read(), isNull);
  });
}
