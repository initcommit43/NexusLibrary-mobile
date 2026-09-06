import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/features/library/application/library_view_mode.dart';
import 'package:nexus_library/src/features/library/data/view_mode_store.dart';
import 'package:nexus_library/src/features/library/domain/library_view.dart';

import 'library_fakes.dart';

void main() {
  late FakeViewModeStore store;
  late ProviderContainer container;

  ProviderContainer containerWith(FakeViewModeStore fake) {
    store = fake;
    return ProviderContainer(overrides: [viewModeStoreProvider.overrideWithValue(fake)]);
  }

  tearDown(() => container.dispose());

  test('opens on the grid until the reader chooses otherwise', () async {
    container = containerWith(FakeViewModeStore());

    expect(await container.read(libraryViewModeProvider.future), LibraryView.grid);
  });

  test('starts on the stored choice', () async {
    container = containerWith(FakeViewModeStore(stored: LibraryView.list));

    expect(await container.read(libraryViewModeProvider.future), LibraryView.list);
  });

  test('a choice is applied and written down', () async {
    container = containerWith(FakeViewModeStore());
    await container.read(libraryViewModeProvider.future);

    await container.read(libraryViewModeProvider.notifier).choose(LibraryView.list);

    expect(container.read(libraryViewModeProvider).value, LibraryView.list);
    expect(store.stored, LibraryView.list);
  });

  test('a choice that cannot be written down still holds for this launch', () async {
    container = containerWith(FakeViewModeStore(failsToWrite: true));
    await container.read(libraryViewModeProvider.future);

    await expectLater(
      container.read(libraryViewModeProvider.notifier).choose(LibraryView.list),
      throwsException,
    );

    expect(container.read(libraryViewModeProvider).value, LibraryView.list);
  });

  test('each view knows the one the toggle switches to', () {
    expect(LibraryView.grid.other, LibraryView.list);
    expect(LibraryView.list.other, LibraryView.grid);
  });
}
