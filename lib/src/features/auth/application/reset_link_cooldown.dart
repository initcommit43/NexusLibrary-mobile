import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reset_link_cooldown.g.dart';

/// Whether a reset link was just asked for, so the button cannot be leaned on.
///
/// The server caps an address at five links an hour and answers 204 whether it sent one or
/// not, so a reader who keeps asking is told nothing and gets nothing back. There is no error
/// to show and no way to find out, which leaves holding the button off as the only honest
/// thing the app can do about it.
///
/// Kept alive above the screen on purpose: the screen is replaced by a notice after a send and
/// built again from nothing if the reader comes back, so a hold kept inside it would let go at
/// exactly the moment it was needed.
///
/// One timer rather than a ticking countdown. A live count would need a timer per second, and
/// the number it showed would be worth less than the sentence it sat in.
@Riverpod(keepAlive: true)
class ResetLinkCooldown extends _$ResetLinkCooldown {
  /// Long enough that a second tap is a decision rather than a reflex, and far short of the
  /// server's own hour: this exists to stop hammering, not to enforce the cap.
  static const Duration window = Duration(seconds: 60);

  Timer? _release;
  String? _address;

  /// The address currently being held, or null when nothing is.
  @override
  String? build() {
    ref.onDispose(() => _release?.cancel());
    return null;
  }

  void start(String address) {
    _address = _normalise(address);
    state = _address;
    _release?.cancel();
    _release = Timer(window, () {
      _address = null;
      state = null;
    });
  }

  /// Whether this particular address is the one waiting. The cap is per account, so asking
  /// about a different address is a different question and is let through.
  bool holds(String address) => state != null && _normalise(address) == state;

  static String _normalise(String address) => address.trim().toLowerCase();
}
