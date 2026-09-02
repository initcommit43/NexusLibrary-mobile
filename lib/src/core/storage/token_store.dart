import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the refresh token lives between launches.
///
/// The access token is deliberately never written down. It expires in fifteen minutes, so a
/// cold start has to refresh regardless, and persisting it would only widen what a stolen
/// device gives up.
class TokenStore {
  TokenStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage(iOptions: _keychain);

  /// Readable after a reboot once the user has unlocked once, so a refresh can run without
  /// the app being in the foreground; tied to this device, so a backup restored onto a new
  /// phone does not carry a live session across with it.
  static const IOSOptions _keychain = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );

  static const String _refreshTokenKey = 'nexus.refresh_token';

  final FlutterSecureStorage _storage;

  Future<String?> read() => _storage.read(key: _refreshTokenKey);

  Future<void> write(String refreshToken) =>
      _storage.write(key: _refreshTokenKey, value: refreshToken);

  Future<void> clear() => _storage.delete(key: _refreshTokenKey);
}
