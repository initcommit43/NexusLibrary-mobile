import 'dart:convert';
import 'dart:ui' show Rect;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart' show ShareResultStatus;

import '../data/export_sheet.dart';
import '../data/settings_api.dart';

part 'data_export.g.dart';

/// The copy of everything the deployment holds about the reader, on its way off the device.
///
/// Written out indented rather than as the single line the wire carries: someone exercising
/// their right to a copy of their data is entitled to one they can actually read, and the
/// file is the whole of what they get.
@riverpod
class DataExport extends _$DataExport {
  @override
  void build() {}

  /// [origin] is where an iPad should point the sheet; a phone ignores it.
  Future<ShareResultStatus> share({Rect? origin}) async {
    // Both are taken before the request, not after it: nothing watches this provider, so it
    // is disposed while the export is still in flight.
    final api = ref.read(settingsApiProvider);
    final sheet = ref.read(exportSheetProvider);

    final data = await api.exportAccount();

    return sheet.offer(
      fileName: _fileName(data['exportedAt']),
      bytes: utf8.encode(const JsonEncoder.withIndent('  ').convert(data)),
      origin: origin,
    );
  }

  /// Named for the day it was taken, which is what tells two of them apart in a folder a year
  /// later. The server's own stamp rather than the phone's clock, and today only if that
  /// stamp is missing or unreadable.
  static String _fileName(Object? exportedAt) {
    final taken = DateTime.tryParse('$exportedAt')?.toLocal() ?? DateTime.now();
    final month = taken.month.toString().padLeft(2, '0');
    final day = taken.day.toString().padLeft(2, '0');

    return 'nexus-data-${taken.year}-$month-$day.json';
  }
}
