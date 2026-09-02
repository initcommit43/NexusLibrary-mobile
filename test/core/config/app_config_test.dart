import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/config/app_config.dart';

void main() {
  group('AppConfig.forOrigin', () {
    test('composes the versioned base url', () {
      final config = AppConfig.forOrigin('https://api.example.com');

      expect(config.apiBaseUrl, 'https://api.example.com/api/v1');
    });

    test('drops a trailing slash so the path is never doubled', () {
      final config = AppConfig.forOrigin('https://api.example.com/');

      expect(config.apiBaseUrl, 'https://api.example.com/api/v1');
    });

    test('rejects cleartext', () {
      expect(
        () => AppConfig.forOrigin('http://api.example.com'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects a missing origin rather than falling back to one', () {
      expect(() => AppConfig.forOrigin(''), throwsA(isA<ArgumentError>()));
      expect(() => AppConfig.forOrigin('   '), throwsA(isA<ArgumentError>()));
    });
  });
}
