import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/features/home/application/current_module.dart';
import 'package:nexus_library/src/features/home/data/module_store.dart';
import 'package:nexus_library/src/features/home/domain/nexus_module.dart';

class _FakeModuleStore implements ModuleStore {
  _FakeModuleStore({this.stored, this.failsToWrite = false});

  String? stored;
  bool failsToWrite;

  @override
  Future<String?> read() async => stored;

  @override
  Future<void> write(String slug) async {
    if (failsToWrite) {
      throw Exception('no room on the device');
    }
    stored = slug;
  }
}

void main() {
  late _FakeModuleStore store;
  late ProviderContainer container;

  ProviderContainer containerWith(_FakeModuleStore fake) {
    store = fake;
    return ProviderContainer(overrides: [moduleStoreProvider.overrideWithValue(fake)]);
  }

  tearDown(() => container.dispose());

  test('opens on the first module until the reader has been anywhere', () async {
    container = containerWith(_FakeModuleStore());

    expect((await container.read(currentModuleProvider.future)).slug, nexusModules.first.slug);
  });

  test('opens on the module last used', () async {
    container = containerWith(_FakeModuleStore(stored: 'anime'));

    expect((await container.read(currentModuleProvider.future)).label, 'Anime & Manga');
  });

  test('falls back rather than failing on a slug this build does not know', () async {
    container = containerWith(_FakeModuleStore(stored: 'podcasts'));

    expect((await container.read(currentModuleProvider.future)).slug, nexusModules.first.slug);
  });

  test('moving module is applied and written down', () async {
    container = containerWith(_FakeModuleStore());
    await container.read(currentModuleProvider.future);
    final anime = moduleForSlug('anime')!;

    await container.read(currentModuleProvider.notifier).choose(anime);

    expect(container.read(currentModuleProvider).value?.slug, 'anime');
    expect(store.stored, 'anime');
  });

  test('a move that cannot be written down still holds for this launch', () async {
    container = containerWith(_FakeModuleStore(failsToWrite: true));
    await container.read(currentModuleProvider.future);
    final books = moduleForSlug('books')!;

    await expectLater(
      container.read(currentModuleProvider.notifier).choose(books),
      throwsException,
    );
    expect(container.read(currentModuleProvider).value?.slug, 'books');
  });

  group('the registry', () {
    test('names its types only where a module holds more than one', () {
      expect(moduleForSlug('anime')!.namesTypes, isTrue);
      expect(moduleForSlug('games')!.namesTypes, isFalse);
    });

    test('names the medium on an in-progress shelf only where two share a verb', () {
      // A film and a show are both "watching", so the shelves have to say which is which.
      final film = moduleForSlug('film')!;
      expect(
        film.types.map((type) => inProgressShelfLabel(film, type)),
        <String>['Watching Films', 'Watching Shows'],
      );

      final anime = moduleForSlug('anime')!;
      expect(
        anime.types.map((type) => inProgressShelfLabel(anime, type)),
        <String>['Watching', 'Reading'],
      );

      final games = moduleForSlug('games')!;
      expect(inProgressShelfLabel(games, games.types.single), 'Playing');
    });

    test('gives each medium its own verb', () {
      final anime = moduleForSlug('anime')!;
      expect(anime.types.map((t) => t.inProgressVerb), <String>['Watching', 'Reading']);
      expect(moduleForSlug('games')!.types.single.inProgressVerb, 'Playing');
    });
  });
}
