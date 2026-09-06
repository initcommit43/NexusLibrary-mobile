// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_sheet.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(exportSheet)
final exportSheetProvider = ExportSheetProvider._();

final class ExportSheetProvider
    extends $FunctionalProvider<ExportSheet, ExportSheet, ExportSheet>
    with $Provider<ExportSheet> {
  ExportSheetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exportSheetProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exportSheetHash();

  @$internal
  @override
  $ProviderElement<ExportSheet> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ExportSheet create(Ref ref) {
    return exportSheet(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExportSheet value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExportSheet>(value),
    );
  }
}

String _$exportSheetHash() => r'9746a6f37de66ca24a757834037d64750d7978a9';
