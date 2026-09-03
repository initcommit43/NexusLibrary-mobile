import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/features/update/domain/app_version.dart';

void main() {
  test('reads the three numbers', () {
    expect(AppVersion.tryParse('1.4.2'), const AppVersion(1, 4, 2));
  });

  test('ignores the build number, which says nothing about what the app can do', () {
    expect(AppVersion.tryParse('1.4.2+87'), const AppVersion(1, 4, 2));
  });

  test('ignores a pre-release suffix for the same reason', () {
    expect(AppVersion.tryParse('2.0.0-beta.3'), const AppVersion(2, 0, 0));
  });

  test('returns null for anything it cannot read, rather than guessing', () {
    expect(AppVersion.tryParse('1.4'), isNull);
    expect(AppVersion.tryParse('1.4.x'), isNull);
    expect(AppVersion.tryParse(''), isNull);
    expect(AppVersion.tryParse('-1.0.0'), isNull);
  });

  test('orders by major, then minor, then patch', () {
    expect(const AppVersion(1, 4, 2) >= const AppVersion(1, 4, 2), isTrue);
    expect(const AppVersion(1, 4, 3) >= const AppVersion(1, 4, 2), isTrue);
    expect(const AppVersion(1, 5, 0) >= const AppVersion(1, 4, 9), isTrue);
    expect(const AppVersion(2, 0, 0) >= const AppVersion(1, 9, 9), isTrue);
    expect(const AppVersion(1, 4, 1) >= const AppVersion(1, 4, 2), isFalse);
    expect(const AppVersion(0, 9, 9) >= const AppVersion(1, 0, 0), isFalse);
  });

  test('does not compare ten as though it were one', () {
    expect(const AppVersion(1, 10, 0) >= const AppVersion(1, 9, 0), isTrue);
  });
}
