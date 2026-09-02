/// Where this build talks to, and the one thing the client is not allowed to guess.
///
/// Supplied with `--dart-define` at build time rather than defaulted in source. A default is
/// how a development host ends up inside a release build, and an origin compiled into a
/// shipped binary can only be corrected by shipping another one.
class AppConfig {
  const AppConfig._(this.origin);

  /// Read from `--dart-define=NEXUS_API_ORIGIN=https://<host>`.
  factory AppConfig.fromEnvironment() =>
      AppConfig.forOrigin(const String.fromEnvironment(originKey));

  /// Split out from [AppConfig.fromEnvironment] because `String.fromEnvironment` resolves at
  /// compile time, which leaves a test nothing to vary.
  factory AppConfig.forOrigin(String origin) {
    final trimmed = origin.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError(
        'Missing --dart-define=$originKey. Pass the deployment origin, '
        'for example https://api.example.com',
      );
    }
    if (!trimmed.startsWith('https://')) {
      throw ArgumentError(
        '$originKey must be https. A refresh token does not travel in cleartext.',
      );
    }
    return AppConfig._(
      trimmed.endsWith('/') ? trimmed.substring(0, trimmed.length - 1) : trimmed,
    );
  }

  static const String originKey = 'NEXUS_API_ORIGIN';

  /// Mirrors `dev.nexus.config.ApiPaths` on the backend. Changing it strands every installed
  /// build that has not updated, so it is a release decision rather than a refactor.
  static const String apiPath = '/api/v1';

  /// Scheme and host of the deployment, with no trailing slash.
  final String origin;

  String get apiBaseUrl => '$origin$apiPath';
}
