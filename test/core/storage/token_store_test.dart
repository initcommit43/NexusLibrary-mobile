import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/storage/token_store.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('reads back what it wrote', () async {
    final store = TokenStore();

    await store.write('refresh-token');

    expect(await store.read(), 'refresh-token');
  });

  test('reads null before anything is stored', () async {
    expect(await TokenStore().read(), isNull);
  });

  test('clear leaves nothing behind', () async {
    final store = TokenStore();
    await store.write('refresh-token');

    await store.clear();

    expect(await store.read(), isNull);
  });

  test('a write replaces the previous token, since every refresh rotates', () async {
    final store = TokenStore();
    await store.write('first');

    await store.write('second');

    expect(await store.read(), 'second');
  });
}
