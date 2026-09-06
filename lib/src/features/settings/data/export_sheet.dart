import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'export_sheet.g.dart';

/// Hands a file to whatever the device can keep it with — Files, Mail, a cloud drive.
///
/// Thin on purpose. A phone has no downloads folder, so the platform sheet is the only place
/// an export can go; wrapping it means nothing above here has to know that, and a test can
/// stand in for a sheet that cannot be driven from one.
class ExportSheet {
  const ExportSheet();

  Future<ShareResultStatus> offer({
    required String fileName,
    required Uint8List bytes,
    Rect? origin,
  }) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile.fromData(bytes, mimeType: 'application/json')],
        // The name an XFile is built with is dropped everywhere but the web, so this is what
        // the reader actually ends up with on disk.
        fileNameOverrides: <String>[fileName],
        // An iPad draws the sheet as a popover and refuses without something to point it at.
        // Ignored on a phone, where the sheet comes up from the bottom regardless.
        sharePositionOrigin: origin,
      ),
    );

    return result.status;
  }
}

@Riverpod(keepAlive: true)
ExportSheet exportSheet(Ref ref) => const ExportSheet();
