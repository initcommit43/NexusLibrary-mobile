import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/auth/domain/auth_refusals.dart';

ServerFailure _refused(
  int status, {
  Map<String, String> fieldErrors = const <String, String>{},
}) => ServerFailure('refused', status: status, fieldErrors: fieldErrors);

void main() {
  group('RegistrationOutcome', () {
    test('reads 403 as registration being closed, not as a bad form', () {
      expect(RegistrationOutcome.of(_refused(403)), RegistrationOutcome.closed);
    });

    test('reads 501 as a deployment with no mailer', () {
      expect(RegistrationOutcome.of(_refused(501)), RegistrationOutcome.unavailable);
    });

    test('reads 400 as something the person can correct', () {
      expect(RegistrationOutcome.of(_refused(400)), RegistrationOutcome.invalid);
    });

    test('falls back rather than guessing at an unfamiliar refusal', () {
      expect(RegistrationOutcome.of(_refused(409)), RegistrationOutcome.failed);
    });

    test('treats being unable to reach the server as a plain failure', () {
      expect(
        RegistrationOutcome.of(const NetworkFailure('offline')),
        RegistrationOutcome.failed,
      );
    });
  });

  group('isEmailUnverified', () {
    test('recognises the unconfirmed address behind a correct password', () {
      final failure = _refused(403, fieldErrors: <String, String>{'email': 'unverified'});

      expect(failure.isEmailUnverified, isTrue);
    });

    test(
      'does not mistake registration being closed for it, which shares the status',
      () {
        expect(_refused(403).isEmailUnverified, isFalse);
        expect(RegistrationOutcome.of(_refused(403)), RegistrationOutcome.closed);
      },
    );

    test('ignores a field error that says something else about the address', () {
      final failure = _refused(403, fieldErrors: <String, String>{'email': 'is already taken'});

      expect(failure.isEmailUnverified, isFalse);
    });

    test('ignores the same field error under a different status', () {
      final failure = _refused(400, fieldErrors: <String, String>{'email': 'unverified'});

      expect(failure.isEmailUnverified, isFalse);
    });

    test('is false when the server was never reached', () {
      expect(const NetworkFailure('offline').isEmailUnverified, isFalse);
    });
  });
}
