import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nexus_library/src/app.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/auth/domain/auth_user.dart';
import 'package:nexus_library/src/features/catalog/data/catalog_api.dart';
import 'package:nexus_library/src/features/catalog/domain/media_detail.dart';
import 'package:nexus_library/src/features/media/presentation/media_detail_screen.dart';
import 'package:nexus_library/src/features/studio/presentation/studio_screen.dart';
import 'package:nexus_library/src/routing/app_router.dart';
import 'package:nexus_library/src/routing/detail_routes.dart';

import '../features/catalog/catalog_fakes.dart';
import '../features/catalog/detail_fixtures.dart';

const AuthUser _reader = AuthUser(id: 1, email: 'reader@example.com', username: 'reader');

class _SignedIn extends AuthController {
  @override
  Future<AuthUser?> build() async => _reader;
}

void main() {
  group('sourceFromPath', () {
    test('reads back the wire name a path was written with', () {
      for (final source in Source.values.where((source) => source != Source.unknown)) {
        expect(sourceFromPath(source.wire), source);
      }
    });

    test('is unknown for a source this build has never heard of', () {
      expect(sourceFromPath('MAL'), Source.unknown);
      expect(sourceFromPath(null), Source.unknown);
    });
  });

  testWidgets('openMedia and openStudio push their pages with the source wire name', (
    tester,
  ) async {
    final router = GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, state) => Column(
            children: <Widget>[
              TextButton(
                onPressed: () => openMedia(
                  context,
                  source: Source.openLibrary,
                  externalId: 'works/OL45804W',
                ),
                child: const Text('title'),
              ),
              TextButton(
                onPressed: () => openStudio(context, source: Source.anilist, studioId: '314'),
                child: const Text('studio'),
              ),
            ],
          ),
        ),
        GoRoute(
          path: '/media/:source/:externalId',
          name: 'media',
          builder: (context, state) =>
              Text('${state.pathParameters['source']} ${state.pathParameters['externalId']}'),
        ),
        GoRoute(
          path: '/studio/:source/:studioId',
          name: 'studio',
          builder: (context, state) =>
              Text('${state.pathParameters['source']} ${state.pathParameters['studioId']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    await tester.tap(find.text('title'));
    await tester.pumpAndSettle();
    // An id carrying a slash still arrives whole.
    expect(find.text('OPEN_LIBRARY works/OL45804W'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('studio'));
    await tester.pumpAndSettle();
    expect(find.text('ANILIST 314'), findsOneWidget);
  });

  group('the app router', () {
    late ProviderContainer container;

    Future<void> launch(WidgetTester tester) async {
      container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(_SignedIn.new),
          catalogApiProvider.overrideWithValue(
            FakeCatalogApi(titles: <String, MediaDetail>{'ANILIST/1': reZero()}),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const NexusLibraryApp()),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('opens a title over the tabs, read from its path', (tester) async {
      await launch(tester);

      unawaited(container.read(appRouterProvider).push('/media/ANILIST/1'));
      await tester.pumpAndSettle();

      final screen = tester.widget<MediaDetailScreen>(find.byType(MediaDetailScreen));
      expect(screen.source, Source.anilist);
      expect(screen.externalId, '1');
    });

    testWidgets('opens a studio, read from its path', (tester) async {
      await launch(tester);

      unawaited(container.read(appRouterProvider).push('/studio/ANILIST/314'));
      await tester.pumpAndSettle();

      final screen = tester.widget<StudioScreen>(find.byType(StudioScreen));
      expect(screen.source, Source.anilist);
      expect(screen.studioId, '314');
    });
  });
}
