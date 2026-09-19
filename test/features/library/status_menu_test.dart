import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/progress_unit.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/poster_card.dart';
import 'package:nexus_library/src/features/library/application/library_controller.dart';
import 'package:nexus_library/src/features/library/application/tracked_status.dart';
import 'package:nexus_library/src/features/library/data/entries_api.dart';
import 'package:nexus_library/src/features/library/domain/entry_update.dart';
import 'package:nexus_library/src/features/library/domain/track_request.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';
import 'package:nexus_library/src/features/library/presentation/widgets/edit_entry_sheet.dart';

const _tracked = Source.anilist;
const _trackedId = '154587';
const _untrackedId = '21';

const _frieren = TrackedItem(
  id: 7,
  mediaType: MediaType.anime,
  source: _tracked,
  externalId: _trackedId,
  title: 'Frieren',
  status: TrackingStatus.inProgress,
  isFavourite: false,
  progressCurrent: 16,
  progressMax: 28,
  progressUnit: ProgressUnit.episodes,
);

/// Answers with one entry and nothing else: these tests only ask what the library holds.
class _FakeEntriesApi implements EntriesApi {
  @override
  Future<List<TrackedItem>> list() async => <TrackedItem>[_frieren];

  @override
  Future<TrackedItem> get(int entryId) => throw UnimplementedError();

  final List<TrackRequest> tracked = <TrackRequest>[];

  @override
  Future<TrackedItem> track(TrackRequest request) async {
    tracked.add(request);
    return _frieren;
  }

  @override
  Future<TrackedItem> update(int entryId, EntryUpdate change) => throw UnimplementedError();

  @override
  Future<void> delete(int entryId) => throw UnimplementedError();

  @override
  Future<List<TrackedItem>> reorderFavourites(List<int> entryIds) => throw UnimplementedError();
}

void main() {
  late ProviderContainer container;
  late _FakeEntriesApi api;

  Future<ProviderContainer> library() async {
    api = _FakeEntriesApi();
    final made = ProviderContainer(
      overrides: [entriesApiProvider.overrideWithValue(api)],
    );
    addTearDown(made.dispose);
    // Held the way a screen showing covers would hold it, so the lookup has an answer.
    made.listen(libraryProvider, (_, _) {});
    await made.read(libraryProvider.future);
    return made;
  }

  group('the entry behind a cover', () {
    test("is the reader's own entry for that title", () async {
      container = await library();

      final entry = container.read(trackedEntryProvider(_tracked, _trackedId));

      expect(entry?.id, 7);
    });

    test('is null for a title they do not track', () async {
      container = await library();

      expect(container.read(trackedEntryProvider(_tracked, _untrackedId)), isNull);
    });
  });

  group('the status menu on a cover', () {
    /// One card, with the cover itself counting presses so a tap that should have been caught
    /// by the menu can be told from one that fell through to the title.
    Future<int Function()> pumpCard(WidgetTester tester, {required String externalId}) async {
      tester.view.physicalSize = const Size(1206, 2622);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      container = await library();
      var opened = 0;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: NexusTheme.light(),
            home: Scaffold(
              body: Center(
                child: Consumer(
                  builder: (context, ref, _) => GestureDetector(
                    onTap: () => opened++,
                    behavior: HitTestBehavior.opaque,
                    child: PosterCard(
                      title: 'Frieren',
                      caption: 'Ep 16 of 28',
                      onStatusPressed: () => showEditSheetForTitle(
                        context,
                        ref,
                        source: _tracked,
                        externalId: externalId,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      return () => opened;
    }

    testWidgets('opens the edit sheet for a title the reader tracks', (tester) async {
      await pumpCard(tester, externalId: _trackedId);

      await tester.tap(find.byIcon(CupertinoIcons.ellipsis));
      await tester.pumpAndSettle();

      expect(find.byType(EditEntrySheet), findsOneWidget);
    });

    testWidgets('opens the same sheet for a title they do not track', (tester) async {
      await pumpCard(tester, externalId: _untrackedId);

      await tester.tap(find.byIcon(CupertinoIcons.ellipsis));
      await tester.pumpAndSettle();

      expect(find.byType(EditEntrySheet), findsOneWidget);
    });

    testWidgets('offers delete on a title that is in the library', (tester) async {
      await pumpCard(tester, externalId: _trackedId);

      await tester.tap(find.byIcon(CupertinoIcons.ellipsis));
      await tester.pumpAndSettle();

      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('offers no delete on a title that is not', (tester) async {
      await pumpCard(tester, externalId: _untrackedId);

      await tester.tap(find.byIcon(CupertinoIcons.ellipsis));
      await tester.pumpAndSettle();

      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('saving a title that is not tracked yet is what adds it', (tester) async {
      await pumpCard(tester, externalId: _untrackedId);
      await tester.tap(find.byIcon(CupertinoIcons.ellipsis));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(CupertinoIcons.checkmark));
      await tester.pumpAndSettle();

      expect(api.tracked, hasLength(1));
      expect(api.tracked.single.toJson(), containsPair('externalId', _untrackedId));
      // What a title goes onto a list as, until the reader says otherwise.
      expect(api.tracked.single.toJson(), containsPair('status', 'PLANNING'));
    });

    testWidgets('keeps the press off the title underneath it', (tester) async {
      final opened = await pumpCard(tester, externalId: _trackedId);

      await tester.tap(find.byIcon(CupertinoIcons.ellipsis));
      await tester.pumpAndSettle();

      expect(opened(), 0);
    });

    testWidgets('is still drawn on a cover with nothing to open', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: NexusTheme.light(),
          home: const Scaffold(
            body: Center(child: PosterCard(title: 'Frieren', caption: '2023')),
          ),
        ),
      );

      expect(find.byIcon(CupertinoIcons.ellipsis), findsOneWidget);
    });
  });
}
