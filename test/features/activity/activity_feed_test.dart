import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/activity_type.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/activity/application/activity_feed.dart';
import 'package:nexus_library/src/features/activity/data/activity_api.dart';
import 'package:nexus_library/src/features/activity/domain/activity_day.dart';
import 'package:nexus_library/src/features/activity/domain/activity_event.dart';

ActivityEvent _event(String id) => ActivityEvent(
  id: id,
  type: ActivityType.progress,
  createdAt: DateTime.utc(2026, 9, 2),
);

class _FakeActivityApi implements ActivityApi {
  List<ActivityEvent> events = <ActivityEvent>[_event('own:1'), _event('own:2')];

  final List<String> forgotten = <String>[];

  /// Set to make forgetting fail, the way a refusal from the server would.
  ApiFailure? refuseWith;

  @override
  Future<List<ActivityEvent>> feed({int limit = ActivityApi.defaultLimit}) async => events;

  @override
  Future<void> forget(String activityId) async {
    final refusal = refuseWith;
    if (refusal != null) {
      throw refusal;
    }
    forgotten.add(activityId);
  }

  @override
  Future<List<ActivityDay>> history({
    int weeks = 30,
    List<MediaType> mediaTypes = const <MediaType>[],
  }) async => const <ActivityDay>[];
}

void main() {
  late _FakeActivityApi api;
  late ProviderContainer container;

  setUp(() {
    api = _FakeActivityApi();
    container = ProviderContainer(
      overrides: [activityApiProvider.overrideWithValue(api)],
    );
    addTearDown(container.dispose);
  });

  test('drops a forgotten row without refetching the feed', () async {
    await container.read(activityFeedProvider.future);

    await container.read(activityFeedProvider.notifier).forget('own:1');

    expect(api.forgotten, <String>['own:1']);
    expect(
      container.read(activityFeedProvider).value!.map((event) => event.id),
      <String>['own:2'],
    );
  });

  test('keeps the row when the server refuses to forget it', () async {
    await container.read(activityFeedProvider.future);
    api.refuseWith = const ServerFailure('That is not yours to forget.', status: 404);

    // The failure is reported rather than swallowed, and the row stays: the server still has
    // it, so showing it gone would be a lie the next refresh would undo.
    await expectLater(
      container.read(activityFeedProvider.notifier).forget('own:1'),
      throwsA(isA<ServerFailure>()),
    );
    expect(
      container.read(activityFeedProvider).value!.map((event) => event.id),
      <String>['own:1', 'own:2'],
    );
  });
}
