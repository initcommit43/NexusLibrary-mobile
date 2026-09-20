import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/settings_api.dart';
import '../domain/content_visibility.dart';

part 'content_settings.g.dart';

/// What the reader may see of 18+ titles.
///
/// Every change answers with the whole of the settings rather than the field that moved, so
/// the state is replaced with what came back: turning one switch on can be refused by a rule
/// about the account, and the server is the only thing that knows.
@riverpod
class ContentSettings extends _$ContentSettings {
  @override
  Future<ContentVisibility> build() => ref.read(settingsApiProvider).content();

  Future<void> showAdult({required bool on}) => _apply(() {
    return ref.read(settingsApiProvider).changeContent(showAdult: on);
  });

  Future<void> blurAdult({required bool on}) => _apply(() {
    return ref.read(settingsApiProvider).changeContent(blurAdult: on);
  });

  /// Sets the date of birth once, which is what decides whether 18+ can be turned on at all.
  /// Answers in the same shape for the same reason.
  Future<void> declareDateOfBirth(DateTime dateOfBirth) => _apply(() {
    return ref.read(settingsApiProvider).declareDateOfBirth(dateOfBirth);
  });

  /// Puts the last known settings back when a change is refused, so the switch returns to
  /// where it was, and rethrows so the screen can say why. The error is not left in the state:
  /// a switch that has reverted and a message above it are two different things.
  Future<void> _apply(Future<ContentVisibility> Function() change) async {
    final previous = state.value;
    try {
      state = AsyncData<ContentVisibility>(await change());
    } catch (error, stack) {
      state = previous == null
          ? AsyncError<ContentVisibility>(error, stack)
          : AsyncData<ContentVisibility>(previous);
      rethrow;
    }
  }
}
