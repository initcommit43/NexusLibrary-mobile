import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/features/settings/application/theme_choice.dart';
import 'package:nexus_library/src/features/settings/data/theme_store.dart';

class _FakeThemeStore implements ThemeStore {
  _FakeThemeStore({this.stored, this.failsToWrite = false});

  ThemeMode? stored;
  bool failsToWrite;

  @override
  Future<ThemeMode?> read() async => stored;

  @override
  Future<void> write(ThemeMode mode) async {
    if (failsToWrite) {
      throw Exception('no room on the device');
    }
    stored = mode == ThemeMode.system ? null : mode;
  }
}

void main() {
  late _FakeThemeStore store;
  late ProviderContainer container;

  ProviderContainer containerWith(_FakeThemeStore fake) {
    store = fake;
    return ProviderContainer(overrides: [themeStoreProvider.overrideWithValue(fake)]);
  }

  tearDown(() => container.dispose());

  test('follows the system until the reader chooses', () async {
    container = containerWith(_FakeThemeStore());

    expect(await container.read(themeChoiceProvider.future), ThemeMode.system);
  });

  test('starts on the stored choice', () async {
    container = containerWith(_FakeThemeStore(stored: ThemeMode.dark));

    expect(await container.read(themeChoiceProvider.future), ThemeMode.dark);
  });

  test('a choice is applied and written down', () async {
    container = containerWith(_FakeThemeStore());
    await container.read(themeChoiceProvider.future);

    await container.read(themeChoiceProvider.notifier).choose(ThemeMode.light);

    expect(container.read(themeChoiceProvider).value, ThemeMode.light);
    expect(store.stored, ThemeMode.light);
  });

  test('choosing the system theme clears the stored choice', () async {
    container = containerWith(_FakeThemeStore(stored: ThemeMode.dark));
    await container.read(themeChoiceProvider.future);

    await container.read(themeChoiceProvider.notifier).choose(ThemeMode.system);

    expect(container.read(themeChoiceProvider).value, ThemeMode.system);
    expect(store.stored, isNull);
  });

  test('a choice that cannot be written down still holds for this launch', () async {
    container = containerWith(_FakeThemeStore(failsToWrite: true));
    await container.read(themeChoiceProvider.future);

    await expectLater(
      container.read(themeChoiceProvider.notifier).choose(ThemeMode.dark),
      throwsException,
    );

    expect(container.read(themeChoiceProvider).value, ThemeMode.dark);
  });
}
