import 'package:flutter/material.dart' show ThemeMode;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/theme_store.dart';

part 'theme_choice.g.dart';

/// Which theme the reader has asked for, or [ThemeMode.system] until they ask for one.
///
/// Kept alive: it is read once at the root of the tree and changes only when the reader
/// changes it. What the modes actually look like is not decided here — the palette waits on
/// the design tokens, and this holds the choice regardless of what it eventually paints.
@Riverpod(keepAlive: true)
class ThemeChoice extends _$ThemeChoice {
  @override
  Future<ThemeMode> build() async =>
      await ref.watch(themeStoreProvider).read() ?? ThemeMode.system;

  /// Applied before it is written down. A preference that cannot reach the disk still holds
  /// for this launch, so the failure is worth reporting but not worth undoing the choice for.
  Future<void> choose(ThemeMode mode) async {
    state = AsyncData<ThemeMode>(mode);
    await ref.read(themeStoreProvider).write(mode);
  }
}
