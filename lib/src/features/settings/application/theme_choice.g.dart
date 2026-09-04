// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_choice.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Which theme the reader has asked for, or [ThemeMode.system] until they ask for one.
///
/// Kept alive: it is read once at the root of the tree and changes only when the reader
/// changes it. What the modes actually look like is not decided here — the palette waits on
/// the design tokens, and this holds the choice regardless of what it eventually paints.

@ProviderFor(ThemeChoice)
final themeChoiceProvider = ThemeChoiceProvider._();

/// Which theme the reader has asked for, or [ThemeMode.system] until they ask for one.
///
/// Kept alive: it is read once at the root of the tree and changes only when the reader
/// changes it. What the modes actually look like is not decided here — the palette waits on
/// the design tokens, and this holds the choice regardless of what it eventually paints.
final class ThemeChoiceProvider
    extends $AsyncNotifierProvider<ThemeChoice, ThemeMode> {
  /// Which theme the reader has asked for, or [ThemeMode.system] until they ask for one.
  ///
  /// Kept alive: it is read once at the root of the tree and changes only when the reader
  /// changes it. What the modes actually look like is not decided here — the palette waits on
  /// the design tokens, and this holds the choice regardless of what it eventually paints.
  ThemeChoiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeChoiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeChoiceHash();

  @$internal
  @override
  ThemeChoice create() => ThemeChoice();
}

String _$themeChoiceHash() => r'd8fb53f359e98c6a5a34eaf5d165e0edc301d453';

/// Which theme the reader has asked for, or [ThemeMode.system] until they ask for one.
///
/// Kept alive: it is read once at the root of the tree and changes only when the reader
/// changes it. What the modes actually look like is not decided here — the palette waits on
/// the design tokens, and this holds the choice regardless of what it eventually paints.

abstract class _$ThemeChoice extends $AsyncNotifier<ThemeMode> {
  FutureOr<ThemeMode> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ThemeMode>, ThemeMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ThemeMode>, ThemeMode>,
              AsyncValue<ThemeMode>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
