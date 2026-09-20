import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/application/auth_controller.dart';
import '../../../core/domain/media_type.dart';
import '../data/settings_api.dart';
import '../domain/cleared_library.dart';
import '../domain/profile_update.dart';

part 'account_controller.g.dart';

/// What the reader can do to their own account.
///
/// Holds no state: the account itself lives in the auth controller, which is the only thing
/// that may say who is signed in. Failures are thrown rather than stored, because the screen
/// that started one is the only thing that knows where to say so.
///
/// Every method here takes hold of the auth controller *before* it calls the server. Nothing
/// watches this provider — a dialog reads it once and lets go — so it is disposed while the
/// request is still in flight, and reaching for `ref` after the await would throw at the worst
/// possible moment: the account already gone, the session still on the device.
@riverpod
class AccountController extends _$AccountController {
  @override
  void build() {}

  Future<void> updateProfile(ProfileUpdate update) async {
    final auth = ref.read(authControllerProvider.notifier);
    final updated = await ref.read(settingsApiProvider).updateProfile(update);
    auth.adoptUser(updated);
  }

  /// The replacement session is adopted before this returns. Every other session the old
  /// password could have left behind is already gone by then, server-side.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final auth = ref.read(authControllerProvider.notifier);
    final session = await ref
        .read(settingsApiProvider)
        .changePassword(currentPassword: currentPassword, newPassword: newPassword);
    await auth.adoptSession(session);
  }

  /// Removes the entries on the chosen shelves. Answers with what went, because the count is
  /// the server's and the screen has no way to work it out.
  Future<ClearedLibrary> clearLibrary(List<MediaType> mediaTypes) =>
      ref.read(settingsApiProvider).clearLibrary(mediaTypes);

  /// Everything the deployment holds about this reader, for them to keep.
  Future<Map<String, dynamic>> export() => ref.read(settingsApiProvider).exportAccount();

  /// App Store review requires this of any app that offers account creation, so it ships in
  /// v1 rather than later. The local session is dropped once the account is gone; there is
  /// nothing left to sign out of.
  Future<void> deleteAccount(String password) async {
    final auth = ref.read(authControllerProvider.notifier);
    await ref.read(settingsApiProvider).deleteAccount(password);
    await auth.handleSessionLost();
  }
}
