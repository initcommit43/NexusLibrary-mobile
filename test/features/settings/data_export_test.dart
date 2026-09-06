import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/settings/application/data_export.dart';
import 'package:nexus_library/src/features/settings/data/export_sheet.dart';
import 'package:nexus_library/src/features/settings/data/settings_api.dart';
import 'package:share_plus/share_plus.dart' show ShareResultStatus;

import 'settings_fakes.dart';

void main() {
  late FakeSettingsApi api;
  late FakeExportSheet sheet;
  late ProviderContainer container;

  setUp(() {
    api = FakeSettingsApi();
    sheet = FakeExportSheet();
    container = ProviderContainer(
      overrides: [
        settingsApiProvider.overrideWithValue(api),
        exportSheetProvider.overrideWithValue(sheet),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<ShareResultStatus> share() =>
      container.read(dataExportProvider.notifier).share();

  test('names the file for the day the server took it', () async {
    await share();

    expect(sheet.fileNames.single, 'nexus-data-2026-09-03.json');
  });

  test('falls back to the day it was asked for when the stamp is unreadable', () async {
    api.exportPayload = <String, dynamic>{'exportedAt': 'not a date'};

    await share();

    final today = DateTime.now();
    final month = today.month.toString().padLeft(2, '0');
    final day = today.day.toString().padLeft(2, '0');
    expect(sheet.fileNames.single, 'nexus-data-${today.year}-$month-$day.json');
  });

  test('hands over the whole document, not a summary of it', () async {
    api.exportPayload = <String, dynamic>{
      'exportedAt': '2026-09-03',
      'account': <String, dynamic>{'email': 'reader@example.com', 'username': 'reader'},
      'entries': <Map<String, dynamic>>[
        <String, dynamic>{'id': 1, 'title': 'Frieren'},
      ],
      'connectedAccounts': <Map<String, dynamic>>[],
      'activity': <Map<String, dynamic>>[
        <String, dynamic>{'type': 'PROGRESS', 'createdAt': '2026-09-01T10:00:00Z'},
      ],
    };

    await share();

    // Nothing is dropped or reshaped on the way out: what the deployment sent is what the
    // reader keeps, which is the whole point of the file.
    expect(sheet.document, api.exportPayload);
  });

  test('is written to be read, not to be parsed', () async {
    api.exportPayload = <String, dynamic>{
      'exportedAt': '2026-09-03',
      'account': <String, dynamic>{'email': 'reader@example.com'},
    };

    await share();

    expect(sheet.text, contains('\n  "account": {\n    "email"'));
  });

  test('a refusal reaches the caller and nothing is handed over', () async {
    api.refuseWith = const ServerFailure('Try again later.', status: 503);

    await expectLater(share(), throwsA(isA<ServerFailure>()));
    expect(sheet.fileNames, isEmpty);
  });

  test('what the reader did with the sheet comes back', () async {
    sheet.answerWith = ShareResultStatus.dismissed;

    expect(await share(), ShareResultStatus.dismissed);
  });
}
