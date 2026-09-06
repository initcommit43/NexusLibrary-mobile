import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/json_endpoints.dart';
import '../../auth/data/session_wire.dart';
import '../../auth/domain/auth_session.dart';
import '../../auth/domain/auth_user.dart';
import '../domain/module_preferences.dart';
import '../domain/profile_banner.dart';
import '../domain/profile_update.dart';
import '../domain/row_order.dart';

part 'settings_api.g.dart';

/// The `/settings` endpoints in the v1 scope: the account, the module switches, the favourite
/// row order and the profile banner. The banner is read but never written — it is chosen on
/// the web, against a library the phone shows a fraction of.
///
/// Every route here reads the reader from the token and takes no id, so there is nothing in
/// a request to tamper with.
class SettingsApi {
  SettingsApi(this._dio);

  final Dio _dio;

  Future<AuthUser> updateProfile(ProfileUpdate update) => sendJson(
    () => _dio.patch<dynamic>('/settings/account', data: update.toJson()),
    (body) => oneJson(body, AuthUser.fromJson),
  );

  /// Changing a password ends every session the old one could have left behind and issues one
  /// more, which is why a session comes back rather than nothing.
  ///
  /// Goes through [nativeSessionRequest] and [readSession] like every other session-opening
  /// call: this endpoint has the same trap login does, and nothing about being in settings
  /// makes it safer.
  Future<AuthSession> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => sendJson(
    () => _dio.post<dynamic>(
      '/settings/account/password',
      data: nativeSessionRequest(<String, dynamic>{
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      }),
    ),
    readSession,
  );

  /// Everything the deployment holds about this reader. Sent as a file to be kept, so it is
  /// handed back untyped: it is the reader's data, not a shape this app reads.
  Future<Map<String, dynamic>> exportAccount() => sendJson(
    () => _dio.get<dynamic>('/settings/account/export'),
    (body) => oneJson(body, (json) => json),
  );

  /// The password is asked for again although the caller is signed in: a token left behind on
  /// a shared machine should not be enough to take the account with it.
  Future<void> deleteAccount(String password) => sendJson(
    () => _dio.delete<void>(
      '/settings/account',
      data: <String, dynamic>{'password': password},
    ),
    (_) {},
  );

  /// Null for a reader who has never chosen one, which is what a bare profile head is.
  Future<ProfileBanner?> profileBanner() => sendJson(
    () => _dio.get<dynamic>('/settings/profile-banner'),
    (body) => maybeJson(body, ProfileBanner.fromJson),
  );

  Future<ModulePreferences> modules() => sendJson(
    () => _dio.get<dynamic>('/settings/modules'),
    (body) => oneJson(body, ModulePreferences.fromJson),
  );

  Future<ModulePreferences> replaceModules(ModulePreferences preferences) => sendJson(
    () => _dio.put<dynamic>('/settings/modules', data: preferences.toJson()),
    (body) => oneJson(body, ModulePreferences.fromJson),
  );

  Future<RowOrder> favouriteRows() => sendJson(
    () => _dio.get<dynamic>('/settings/favourite-rows'),
    (body) => oneJson(body, RowOrder.fromJson),
  );

  Future<RowOrder> replaceFavouriteRows(RowOrder rows) => sendJson(
    () => _dio.put<dynamic>('/settings/favourite-rows', data: rows.toJson()),
    (body) => oneJson(body, RowOrder.fromJson),
  );
}

@Riverpod(keepAlive: true)
SettingsApi settingsApi(Ref ref) => SettingsApi(ref.watch(apiClientProvider));
