// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_export.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The copy of everything the deployment holds about the reader, on its way off the device.
///
/// Written out indented rather than as the single line the wire carries: someone exercising
/// their right to a copy of their data is entitled to one they can actually read, and the
/// file is the whole of what they get.

@ProviderFor(DataExport)
final dataExportProvider = DataExportProvider._();

/// The copy of everything the deployment holds about the reader, on its way off the device.
///
/// Written out indented rather than as the single line the wire carries: someone exercising
/// their right to a copy of their data is entitled to one they can actually read, and the
/// file is the whole of what they get.
final class DataExportProvider extends $NotifierProvider<DataExport, void> {
  /// The copy of everything the deployment holds about the reader, on its way off the device.
  ///
  /// Written out indented rather than as the single line the wire carries: someone exercising
  /// their right to a copy of their data is entitled to one they can actually read, and the
  /// file is the whole of what they get.
  DataExportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dataExportProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dataExportHash();

  @$internal
  @override
  DataExport create() => DataExport();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$dataExportHash() => r'f5ee0b16dbfaf28ab4e2b29a9cd6010d6c0d0f43';

/// The copy of everything the deployment holds about the reader, on its way off the device.
///
/// Written out indented rather than as the single line the wire carries: someone exercising
/// their right to a copy of their data is entitled to one they can actually read, and the
/// file is the whole of what they get.

abstract class _$DataExport extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
