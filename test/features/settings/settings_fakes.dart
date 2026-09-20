import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter/material.dart' show ThemeMode;
import 'package:share_plus/share_plus.dart' show ShareResultStatus;

import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/auth/domain/auth_session.dart';
import 'package:nexus_library/src/features/auth/domain/auth_user.dart';
import 'package:nexus_library/src/features/settings/data/export_sheet.dart';
import 'package:nexus_library/src/features/settings/data/settings_api.dart';
import 'package:nexus_library/src/features/settings/data/theme_store.dart';
import 'package:nexus_library/src/features/settings/domain/cleared_library.dart';
import 'package:nexus_library/src/features/settings/domain/content_visibility.dart';
import 'package:nexus_library/src/features/settings/domain/module_preferences.dart';
import 'package:nexus_library/src/features/settings/domain/profile_banner.dart';
import 'package:nexus_library/src/features/settings/domain/profile_update.dart';
import 'package:nexus_library/src/features/settings/domain/row_order.dart';

/// The stand-ins every settings test shares, so the four of them describe the same account
/// rather than each inventing one.
const AuthUser reader = AuthUser(id: 1, email: 'reader@example.com', username: 'reader');

const AuthUser renamedReader = AuthUser(
  id: 1,
  email: 'reader@example.com',
  username: 'newname',
);

/// What the server hands back in place of a session the old password could have reached.
const AuthSession rotatedSession = AuthSession(
  accessToken: 'access-2',
  refreshToken: 'refresh-2',
  user: reader,
);

/// The settings endpoints, answering from memory.
///
/// Every call goes through [refuseWith], because most of what these screens have to get right
/// is what they do when the server says no.
class FakeSettingsApi implements SettingsApi {
  FakeSettingsApi({
    this.modulePreferences = const ModulePreferences(),
    this.rows = const RowOrder(),
  });

  ModulePreferences modulePreferences;
  RowOrder rows;

  /// What the export endpoint answers with. The default is the smallest document that still
  /// carries the stamp the file is named after.
  Map<String, dynamic> exportPayload = <String, dynamic>{'exportedAt': '2026-09-03'};

  /// Thrown by every call while it is set, standing in for a server that refused.
  ApiFailure? refuseWith;

  /// The disabled set of each replacement, in order. The endpoint takes the whole
  /// arrangement, so what was sent is the only proof the caller read before it wrote.
  final List<List<MediaType>> moduleReplacements = <List<MediaType>>[];

  /// Every password deletion was attempted with, refused or not.
  final List<String> deletionAttempts = <String>[];

  /// The banner the web chose, or null for a reader who never chose one.
  ProfileBanner? banner;

  /// What each profile edit actually sent. Both fields are optional and an omitted one is
  /// left alone, so which of them arrived is the whole behaviour worth asserting.
  final List<ProfileUpdate> profileUpdates = <ProfileUpdate>[];

  /// The content settings the endpoints answer with, and what each change asked for.
  ContentVisibility visibility = const ContentVisibility(
    showAdult: false,
    blurAdult: true,
    adultAllowed: false,
    dateOfBirthSet: false,
  );

  final List<Map<String, bool>> contentChanges = <Map<String, bool>>[];
  final List<DateTime> declaredBirthDates = <DateTime>[];
  final List<List<MediaType>> cleared = <List<MediaType>>[];

  /// What a clear reports having removed.
  ClearedLibrary clearedResult = const ClearedLibrary(entries: 3, activity: 7);

  @override
  Future<ContentVisibility> content() async {
    _refuseIfAsked();
    return visibility;
  }

  @override
  Future<ContentVisibility> changeContent({bool? showAdult, bool? blurAdult}) async {
    contentChanges.add(<String, bool>{
      'showAdult': ?showAdult,
      'blurAdult': ?blurAdult,
    });
    _refuseIfAsked();
    return visibility;
  }

  @override
  Future<ContentVisibility> declareDateOfBirth(DateTime dateOfBirth) async {
    declaredBirthDates.add(dateOfBirth);
    _refuseIfAsked();
    return visibility;
  }

  @override
  Future<ClearedLibrary> clearLibrary(List<MediaType> mediaTypes) async {
    cleared.add(mediaTypes);
    _refuseIfAsked();
    return clearedResult;
  }

  @override
  Future<AuthUser> updateProfile(ProfileUpdate update) async {
    profileUpdates.add(update);
    _refuseIfAsked();
    return renamedReader;
  }

  @override
  Future<AuthSession> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _refuseIfAsked();
    return rotatedSession;
  }

  @override
  Future<Map<String, dynamic>> exportAccount() async {
    _refuseIfAsked();
    return exportPayload;
  }

  @override
  Future<void> deleteAccount(String password) async {
    deletionAttempts.add(password);
    _refuseIfAsked();
  }

  @override
  Future<ProfileBanner?> profileBanner() async {
    _refuseIfAsked();
    return banner;
  }

  @override
  Future<ModulePreferences> modules() async {
    _refuseIfAsked();
    return modulePreferences;
  }

  @override
  Future<ModulePreferences> replaceModules(ModulePreferences preferences) async {
    _refuseIfAsked();
    moduleReplacements.add(preferences.disabled);
    return modulePreferences = preferences;
  }

  @override
  Future<RowOrder> favouriteRows() async {
    _refuseIfAsked();
    return rows;
  }

  @override
  Future<RowOrder> replaceFavouriteRows(RowOrder order) async {
    _refuseIfAsked();
    return rows = order;
  }

  void _refuseIfAsked() {
    final refusal = refuseWith;
    if (refusal != null) {
      throw refusal;
    }
  }
}

/// Records what settings asks of the session, which is the whole point of routing these
/// through the auth controller rather than writing tokens from a settings screen.
class SpyAuthController extends AuthController {
  AuthSession? adopted;
  AuthUser? recorded;
  int sessionsForgotten = 0;
  int signOuts = 0;

  @override
  Future<AuthUser?> build() async => reader;

  @override
  Future<void> adoptSession(AuthSession session) async => adopted = session;

  @override
  void adoptUser(AuthUser user) => recorded = user;

  @override
  Future<void> handleSessionLost() async => sessionsForgotten++;

  @override
  Future<void> signOut() async => signOuts++;
}

/// The theme choice, held in memory rather than on a platform channel.
class FakeThemeStore implements ThemeStore {
  FakeThemeStore({this.stored, this.failsToWrite = false});

  ThemeMode? stored;
  bool failsToWrite;

  @override
  Future<ThemeMode?> read() async => stored;

  @override
  Future<void> write(ThemeMode mode) async {
    if (failsToWrite) {
      throw Exception('no room on the device');
    }
    stored = mode == ThemeMode.system ? null : mode;
  }
}

/// The platform share sheet, which cannot be driven from a test: this records what it was
/// handed instead.
class FakeExportSheet implements ExportSheet {
  final List<String> fileNames = <String>[];
  final List<Uint8List> offered = <Uint8List>[];

  Rect? origin;
  ShareResultStatus answerWith = ShareResultStatus.success;

  @override
  Future<ShareResultStatus> offer({
    required String fileName,
    required Uint8List bytes,
    Rect? origin,
  }) async {
    fileNames.add(fileName);
    offered.add(bytes);
    this.origin = origin;
    return answerWith;
  }

  /// The file as it would land on disk.
  String get text => utf8.decode(offered.last);

  Map<String, dynamic> get document => jsonDecode(text) as Map<String, dynamic>;
}
