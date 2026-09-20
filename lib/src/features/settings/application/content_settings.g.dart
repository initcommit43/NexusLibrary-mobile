// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_settings.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the reader may see of 18+ titles.
///
/// Every change answers with the whole of the settings rather than the field that moved, so
/// the state is replaced with what came back: turning one switch on can be refused by a rule
/// about the account, and the server is the only thing that knows.

@ProviderFor(ContentSettings)
final contentSettingsProvider = ContentSettingsProvider._();

/// What the reader may see of 18+ titles.
///
/// Every change answers with the whole of the settings rather than the field that moved, so
/// the state is replaced with what came back: turning one switch on can be refused by a rule
/// about the account, and the server is the only thing that knows.
final class ContentSettingsProvider
    extends $AsyncNotifierProvider<ContentSettings, ContentVisibility> {
  /// What the reader may see of 18+ titles.
  ///
  /// Every change answers with the whole of the settings rather than the field that moved, so
  /// the state is replaced with what came back: turning one switch on can be refused by a rule
  /// about the account, and the server is the only thing that knows.
  ContentSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contentSettingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contentSettingsHash();

  @$internal
  @override
  ContentSettings create() => ContentSettings();
}

String _$contentSettingsHash() => r'dd181b53431264c33ea60f4a1762ff1afba08d7c';

/// What the reader may see of 18+ titles.
///
/// Every change answers with the whole of the settings rather than the field that moved, so
/// the state is replaced with what came back: turning one switch on can be refused by a rule
/// about the account, and the server is the only thing that knows.

abstract class _$ContentSettings extends $AsyncNotifier<ContentVisibility> {
  FutureOr<ContentVisibility> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<ContentVisibility>, ContentVisibility>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ContentVisibility>, ContentVisibility>,
              AsyncValue<ContentVisibility>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
