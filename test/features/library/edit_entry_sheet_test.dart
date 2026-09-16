import 'package:flutter/cupertino.dart' show CupertinoAlertDialog, CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/progress_unit.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/library/application/library_controller.dart';
import 'package:nexus_library/src/features/library/data/entries_api.dart';
import 'package:nexus_library/src/features/library/domain/entry_update.dart';
import 'package:nexus_library/src/features/library/domain/track_request.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';
import 'package:nexus_library/src/features/library/presentation/widgets/edit_entry_sheet.dart';

TrackedItem _frieren({
  TrackingStatus status = TrackingStatus.inProgress,
  int? rating,
  int? progressCurrent = 16,
  DateTime? startedAt,
}) => TrackedItem(
  id: 7,
  mediaType: MediaType.anime,
  source: Source.anilist,
  externalId: '154587',
  title: 'Frieren',
  status: status,
  isFavourite: false,
  rating: rating,
  progressCurrent: progressCurrent,
  progressMax: 28,
  progressUnit: ProgressUnit.episodes,
  startedAt: startedAt,
);

/// Records what was sent and answers with the entry as the server would save it.
class _FakeEntriesApi implements EntriesApi {
  _FakeEntriesApi(this.entries);

  List<TrackedItem> entries;
  final List<Map<String, dynamic>> updates = <Map<String, dynamic>>[];
  final List<int> deleted = <int>[];
  ApiFailure? refuseWith;

  @override
  Future<List<TrackedItem>> list() async => entries;

  @override
  Future<TrackedItem> get(int entryId) async => entries.firstWhere((e) => e.id == entryId);

  @override
  Future<TrackedItem> track(TrackRequest request) => throw UnimplementedError();

  @override
  Future<TrackedItem> update(int entryId, EntryUpdate change) async {
    _refuseIfAsked();
    final sent = change.toJson();
    updates.add(sent);
    return _frieren(
      status: change.status ?? TrackingStatus.inProgress,
      rating: change.rating,
      progressCurrent: change.progressCurrent ?? 16,
    );
  }

  @override
  Future<void> delete(int entryId) async {
    _refuseIfAsked();
    deleted.add(entryId);
  }

  @override
  Future<List<TrackedItem>> reorderFavourites(List<int> entryIds) =>
      throw UnimplementedError();

  void _refuseIfAsked() {
    final refusal = refuseWith;
    if (refusal != null) throw refusal;
  }
}

void main() {
  late _FakeEntriesApi api;
  late ProviderContainer container;

  Future<void> open(WidgetTester tester, TrackedItem entry) async {
    // An iPhone's logical size, so the whole sheet is on screen without scrolling.
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    api = _FakeEntriesApi(<TrackedItem>[entry]);
    container = ProviderContainer(overrides: [entriesApiProvider.overrideWithValue(api)]);
    addTearDown(container.dispose);
    // Held the way a screen showing the library would hold it.
    container.listen(libraryProvider, (_, _) {});
    await container.read(libraryProvider.future);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: NexusTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showEditEntrySheet(context, entry: entry),
                  child: const Text('Edit'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('draws the fields the server can store and none it cannot', (tester) async {
    await open(tester, _frieren(rating: 85, startedAt: DateTime(2026, 5, 13)));

    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Watching'), findsOneWidget);
    expect(find.text('8.5'), findsOneWidget);
    expect(find.text('/10'), findsOneWidget);
    expect(find.text('16'), findsOneWidget);
    expect(find.text('Episodes'), findsOneWidget);
    expect(find.text('Start date'), findsOneWidget);
    expect(find.text('May 13, 2026'), findsOneWidget);
    expect(find.text('End date'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);

    expect(find.text('Rewatches'), findsNothing);
    expect(find.text('Custom lists'), findsNothing);
    expect(find.text('Hide from status lists'), findsNothing);
    expect(find.text('Private'), findsNothing);
  });

  testWidgets('saves a changed status and the library shows it', (tester) async {
    await open(tester, _frieren());

    await tester.tap(find.text('Watching'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed').last);
    await tester.pumpAndSettle();
    expect(find.byIcon(CupertinoIcons.checkmark), findsWidgets);

    await save(tester);

    expect(api.updates, <Map<String, dynamic>>[
      <String, dynamic>{'status': 'COMPLETED'},
    ]);
    expect(container.read(libraryProvider).value!.single.status, TrackingStatus.completed);
    expect(find.text('Status'), findsNothing);
  });

  testWidgets('steps progress and score and sends only those', (tester) async {
    await open(tester, _frieren());

    await tester.tap(find.bySemanticsLabel('Increase').first);
    await tester.tap(find.bySemanticsLabel('Increase').first);
    await tester.tap(find.bySemanticsLabel('Increase').last);
    await tester.pump();
    expect(find.text('1.0'), findsOneWidget);
    expect(find.text('17'), findsOneWidget);

    await save(tester);

    expect(api.updates, <Map<String, dynamic>>[
      <String, dynamic>{'rating': 10, 'progressCurrent': 17},
    ]);
    expect(container.read(libraryProvider).value!.single.progressCurrent, 17);
  });

  testWidgets('closes without a request when nothing changed', (tester) async {
    await open(tester, _frieren());

    await save(tester);

    expect(api.updates, isEmpty);
    expect(find.text('Status'), findsNothing);
  });

  testWidgets('switches a date on at today', (tester) async {
    await open(tester, _frieren());

    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();
    await save(tester);

    final today = DateTime.now().toIso8601String().split('T').first;
    expect(api.updates.single, <String, dynamic>{'finishedAt': today});
  });

  testWidgets('offers no way to clear a date that is already saved', (tester) async {
    await open(tester, _frieren(startedAt: DateTime(2026, 5, 13)));

    final start = tester.widget<Switch>(find.byType(Switch).first);
    final end = tester.widget<Switch>(find.byType(Switch).last);
    expect(start.value, isTrue);
    expect(start.onChanged, isNull);
    expect(end.onChanged, isNotNull);
  });

  testWidgets('deletes the entry and drops it from the library', (tester) async {
    await open(tester, _frieren());

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(api.deleted, <int>[7]);
    expect(container.read(libraryProvider).value, isEmpty);
    expect(find.text('Status'), findsNothing);
  });

  testWidgets('stays open with the edit intact when the save is refused', (tester) async {
    await open(tester, _frieren());
    api.refuseWith = const NetworkFailure('No connection.');

    await tester.tap(find.bySemanticsLabel('Increase').last);
    await tester.pump();
    await save(tester);

    expect(find.byType(CupertinoAlertDialog), findsOneWidget);
    expect(find.text('No connection.'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('17'), findsOneWidget);
    expect(container.read(libraryProvider).value!.single.progressCurrent, 16);
  });
}
