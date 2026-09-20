import '../../../core/network/api_failure.dart';

/// What became of a sign-up.
///
/// Three of these are not the person's fault and must not be shown as though a box was filled
/// in wrongly, so the status is read here rather than left to a widget printing whatever
/// message came back.
enum RegistrationOutcome {
  /// Accepted. No session was opened: the server mailed a confirmation link, and a native
  /// sign-up must follow it whatever the deployment-wide setting says. That confirmed address
  /// is what pays for being excused a bot check this app has no way to answer.
  awaitingVerification,

  /// Registration is closed on this deployment. Nothing the reader can do.
  closed,

  /// The deployment has no mailer, so the account was deliberately not created — one gated
  /// behind a link that cannot be sent is one nobody could ever open.
  unavailable,

  /// Ordinary validation: password length, username shape, the age gate.
  invalid,

  /// Unreachable, or a refusal with nothing specific to say.
  failed;

  static RegistrationOutcome of(ApiFailure failure) => switch (failure) {
    ServerFailure(status: 403) => RegistrationOutcome.closed,
    ServerFailure(status: 501) => RegistrationOutcome.unavailable,
    ServerFailure(status: 400) => RegistrationOutcome.invalid,
    _ => RegistrationOutcome.failed,
  };
}

extension AuthRefusals on ApiFailure {
  /// The password was right but the address was never confirmed.
  ///
  /// Read from the field error rather than the status on purpose: 403 is also how register
  /// says registration is closed, so the status alone cannot tell the two apart.
  bool get isEmailUnverified =>
      this is ServerFailure &&
      (this as ServerFailure).status == 403 &&
      (this as ServerFailure).fieldErrors['email'] == 'unverified';
}
