import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/json_endpoints.dart';
import '../../auth/data/session_wire.dart';
import '../../auth/domain/auth_session.dart';
import '../../auth/domain/auth_user.dart';
import '../../../core/domain/media_type.dart';
import '../domain/cleared_library.dart';
import '../domain/content_visibility.dart';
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
  /// What the reader may see of 18+ titles, and whether they are allowed to change it.
  Future<ContentVisibility> content() => sendJson(
    () => _dio.get<dynamic>('/settings/content'),
    (body) => oneJson(body, ContentVisibility.fromJson),
  );

  /// Sends only what changed; an omitted field is left alone. Answers with the whole of the
  /// settings, because turning one on can be refused by a rule about the other.
  Future<ContentVisibility> changeContent({bool? showAdult, bool? blurAdult}) => sendJson(
    () => _dio.patch<dynamic>(
      '/settings/content',
      data: <String, dynamic>{
        // Only what changed: an omitted field is left alone by the server.
        'showAdult': ?showAdult,
        'blurAdult': ?blurAdult,
      },
    ),
    (body) => oneJson(body, ContentVisibility.fromJson),
  );

  /// Declares the date of birth for an account made before registration asked for one.
  ///
  /// Answers with the content settings rather than the account: what the reader came here to
  /// change is whether the 18+ switch can be touched. It can be set once and never edited, so
  /// the server refuses a second one.
  Future<ContentVisibility> declareDateOfBirth(DateTime dateOfBirth) => sendJson(
    () => _dio.put<dynamic>(
      '/settings/account/date-of-birth',
      data: <String, dynamic>{'dateOfBirth': _calendarDate(dateOfBirth)},
    ),
    (body) => oneJson(body, ContentVisibility.fromJson),
  );

  /// Deletes every entry on the chosen shelves, and the activity recorded against them.
  ///
  /// A POST rather than a DELETE: this one carries a body naming what to remove, and a DELETE
  /// with a body is the request most likely to be stripped in transit. Answers with what it
  /// removed so the screen can say so rather than guess.
  Future<ClearedLibrary> clearLibrary(List<MediaType> mediaTypes) => sendJson(
    () => _dio.post<dynamic>(
      '/entries/clear',
      data: <String, dynamic>{
        'mediaTypes': <String>[for (final type in mediaTypes) type.wire],
      },
    ),
    (body) => oneJson(body, ClearedLibrary.fromJson),
  );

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

/// The server reads a `LocalDate`. Built by hand rather than cut from [DateTime.toIso8601String]
/// so no time or zone rides along to move a birthday across midnight.
String _calendarDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
