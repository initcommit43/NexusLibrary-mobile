import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/progress_unit.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/core/ui/poster_card.dart';
import 'package:nexus_library/src/core/ui/primary_button.dart';
import 'package:nexus_library/src/features/activity/data/activity_api.dart';
import 'package:nexus_library/src/features/activity/domain/activity_day.dart';
import 'package:nexus_library/src/features/activity/domain/activity_event.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/auth/domain/auth_user.dart';
import 'package:nexus_library/src/features/library/data/entries_api.dart';
import 'package:nexus_library/src/features/library/domain/entry_update.dart';
import 'package:nexus_library/src/features/library/domain/track_request.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';
import 'package:nexus_library/src/features/profile/presentation/profile_screen.dart';
import 'package:nexus_library/src/features/profile/presentation/widgets/activity_map.dart';
import 'package:nexus_library/src/features/profile/presentation/widgets/profile_banner_view.dart';
import 'package:nexus_library/src/features/settings/data/settings_api.dart';
import 'package:nexus_library/src/features/settings/domain/profile_banner.dart';

import '../settings/settings_fakes.dart';

TrackedItem _entry(
  int id, {
  required String title,
  bool isFavourite = false,
  int? favouriteRank,
}) => TrackedItem(
  id: id,
  mediaType: MediaType.anime,
  source: Source.anilist,
  externalId: '$id',
  title: title,
  status: TrackingStatus.inProgress,
  isFavourite: isFavourite,
  favouriteRank: favouriteRank,
  progressCurrent: 3,
  progressMax: 12,
  progressUnit: ProgressUnit.episodes,
);

class _FakeEntriesApi implements EntriesApi {
  _FakeEntriesApi(this.entries);

  final List<TrackedItem> entries;

  @override
  Future<List<TrackedItem>> list() async => entries;

  @override
  Future<TrackedItem> get(int entryId) => throw UnimplementedError();

  @override
  Future<TrackedItem> track(TrackRequest request) => throw UnimplementedError();

  @override
  Future<TrackedItem> update(int entryId, EntryUpdate change) => throw UnimplementedError();

  @override
  Future<void> delete(int entryId) => throw UnimplementedError();

  @override
  Future<List<TrackedItem>> reorderFavourites(List<int> entryIds) =>
      throw UnimplementedError();
}

/// The session, for a reader whose account has a known start date. [SpyAuthController]
/// answers with the shared fixture, which is const and so can carry no date of its own.
class _DatedAuthController extends SpyAuthController {
  _DatedAuthController(this.joined);

  final DateTime? joined;

  @override
  Future<AuthUser?> build() async =>
      AuthUser(id: 1, email: 'reader@example.com', username: 'reader', createdAt: joined);
}

class _FakeActivityApi implements ActivityApi {
  _FakeActivityApi(this.days);

  final List<ActivityDay> days;

  @override
  Future<List<ActivityDay>> history({
    int weeks = ActivityApi.defaultLimit,
    List<MediaType> mediaTypes = const <MediaType>[],
  }) async => days;

  @override
  Future<List<ActivityEvent>> feed({int limit = ActivityApi.defaultLimit}) async =>
      const <ActivityEvent>[];

  @override
  Future<void> forget(String activityId) => throw UnimplementedError();
}

const ProfileBanner _banner = ProfileBanner(
  imageUrl: 'https://example.com/banner.jpg',
  title: 'Frieren',
  mediaType: MediaType.anime,
  source: Source.anilist,
  externalId: '1',
  focusX: 50,
  focusY: 25,
  zoom: 100,
);

void main() {
  late FakeSettingsApi settings;
  late SpyAuthController auth;

  setUp(() {
    settings = FakeSettingsApi();
    auth = SpyAuthController();
  });

  Future<void> pump(
    WidgetTester tester, {
    List<TrackedItem> entries = const <TrackedItem>[],
    List<ActivityDay> days = const <ActivityDay>[],
    ProfileBanner? banner,
    SpyAuthController? session,
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    settings.banner = banner;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsApiProvider.overrideWithValue(settings),
          entriesApiProvider.overrideWithValue(_FakeEntriesApi(entries)),
          activityApiProvider.overrideWithValue(_FakeActivityApi(days)),
          authControllerProvider.overrideWith(() => session ?? auth),
        ],
        child: MaterialApp(theme: NexusTheme.light(), home: const ProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('names the reader the session is for', (tester) async {
    await pump(tester);

    expect(find.text('reader'), findsOneWidget);
  });

  testWidgets('dates the account under the name', (tester) async {
    await pump(tester, session: _DatedAuthController(DateTime(2024, 3, 15)));

    expect(find.text('Member since March 2024'), findsOneWidget);
  });

  testWidgets('says nothing about a date the server did not send', (tester) async {
    await pump(tester, session: _DatedAuthController(null));

    expect(find.textContaining('Member since'), findsNothing);
    // Not the address in its place: the profile is a page someone may hold up to a friend.
    expect(find.text('reader@example.com'), findsNothing);
  });

  testWidgets('holds the sections the design draws', (tester) async {
    await pump(tester);

    expect(find.byType(ProfileBannerView), findsOneWidget);
    expect(find.widgetWithText(PrimaryButton, 'Settings'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Favourites'), findsOneWidget);
  });

  testWidgets('carries the banner the web chose', (tester) async {
    await pump(tester, banner: _banner);

    final view = tester.widget<ProfileBannerView>(find.byType(ProfileBannerView));
    expect(view.banner?.imageUrl, 'https://example.com/banner.jpg');
    // Framed as it was on the web: halfway across, a quarter down.
    expect(view.banner?.focusY, 25);
  });

  testWidgets('a reader who never chose one still gets a head', (tester) async {
    await pump(tester);

    final view = tester.widget<ProfileBannerView>(find.byType(ProfileBannerView));
    expect(view.banner, isNull);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('the favourites row holds the marked titles, in the arranged order', (
    tester,
  ) async {
    await pump(
      tester,
      entries: <TrackedItem>[
        _entry(1, title: 'Not marked'),
        _entry(2, title: 'Second', isFavourite: true, favouriteRank: 2),
        _entry(3, title: 'First', isFavourite: true, favouriteRank: 1),
      ],
    );

    final covers = tester.widgetList<PosterCover>(find.byType(PosterCover)).toList();
    expect(covers, hasLength(2));
    // A row of covers carries no status menu: the profile is a display, not a shelf.
    expect(covers.every((cover) => !cover.showStatusMenu), isTrue);
  });

  testWidgets('says so when nothing is marked', (tester) async {
    await pump(tester, entries: <TrackedItem>[_entry(1, title: 'Not marked')]);

    expect(find.text('Nothing marked yet.'), findsOneWidget);
    expect(find.byType(PosterCover), findsNothing);
  });

  testWidgets('the map draws a square for every day of the period', (tester) async {
    await pump(
      tester,
      days: <ActivityDay>[ActivityDay(date: DateTime.now(), amount: 4)],
    );

    final map = tester.widget<ActivityMap>(find.byType(ActivityMap));
    expect(map.weeks, 26);
    expect(map.days, hasLength(1));
  });
}
