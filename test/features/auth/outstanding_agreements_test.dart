import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/network/api_client.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/core/theme/nexus_theme.dart';
import 'package:nexus_library/src/features/auth/application/auth_controller.dart';
import 'package:nexus_library/src/features/auth/application/outstanding_agreements.dart';
import 'package:nexus_library/src/features/auth/data/agreements_api.dart';
import 'package:nexus_library/src/features/auth/domain/agreement.dart';
import 'package:nexus_library/src/features/auth/presentation/outstanding_agreements_screen.dart';

import '../settings/settings_fakes.dart';

AgreementDocument _doc(Agreement document, String version) => AgreementDocument(
  document: document,
  version: version,
  url: 'https://example.test/${document.wire.toLowerCase()}',
);

class _FakeAgreementsApi implements AgreementsApi {
  List<AgreementDocument> documents = const <AgreementDocument>[];

  /// What each acceptance sent. The server refuses a version that is not current, so which
  /// version went back is the whole of what matters here.
  final List<List<AcceptedAgreement>> accepted = <List<AcceptedAgreement>>[];

  ApiFailure? readFails;
  ApiFailure? acceptFails;

  @override
  Future<List<AgreementDocument>> current() async => documents;
  @override
  Future<AgreementText> text(Agreement document) async => AgreementText(
    document: document,
    version: '2026-09-20',
    title: document.label,
    updated: '20 September 2026',
    markdown: '## A heading\n\nSome words.',
  );

  int outstandingCalls = 0;

  @override
  Future<List<AgreementDocument>> outstanding() async {
    outstandingCalls++;
    final failure = readFails;
    if (failure != null) throw failure;
    return documents;
  }

  @override
  Future<void> accept(List<AcceptedAgreement> agreements) async {
    final failure = acceptFails;
    if (failure != null) throw failure;
    accepted.add(agreements);
  }
}

void main() {
  late _FakeAgreementsApi api;
  late SpyAuthController auth;

  setUp(() {
    api = _FakeAgreementsApi();
    auth = SpyAuthController();
  });

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: [
        agreementsApiProvider.overrideWithValue(api),
        authControllerProvider.overrideWith(() => auth),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  group('the list', () {
    test('is empty until a session says otherwise', () {
      final c = container();

      expect(c.read(outstandingAgreementsProvider), isEmpty);
    });

    test('holds what a session response said, without asking', () {
      final c = container();

      c.read(outstandingAgreementsProvider.notifier).seed(<AgreementDocument>[
        _doc(Agreement.terms, '2026-10-01'),
        _doc(Agreement.privacy, '2026-09-20'),
      ]);

      expect(
        c.read(outstandingAgreementsProvider).map((d) => d.document),
        <Agreement>[Agreement.terms, Agreement.privacy],
      );
      // Told, not asked: a request here would let the shell draw before the answer landed.
      expect(api.outstandingCalls, 0);
    });

    test('accepting sends every document at the version it arrived with', () async {
      final c = container();
      final documents = <AgreementDocument>[
        _doc(Agreement.terms, '2026-10-01'),
        _doc(Agreement.eula, '2026-09-19'),
      ];
      c.read(outstandingAgreementsProvider.notifier).seed(documents);

      await c.read(outstandingAgreementsProvider.notifier).acceptAll(documents);

      // A stale version is refused outright rather than corrected, so these have to be the
      // versions that came back with the documents.
      expect(
        api.accepted.single.map((a) => '${a.document.wire}@${a.version}'),
        <String>['TERMS@2026-10-01', 'EULA@2026-09-19'],
      );
      expect(c.read(outstandingAgreementsProvider), isEmpty);
    });

    test('a refused acceptance leaves the list alone', () async {
      final c = container();
      final documents = <AgreementDocument>[_doc(Agreement.terms, 'stale')];
      c.read(outstandingAgreementsProvider.notifier).seed(documents);
      api.acceptFails = const ServerFailure('That version is no longer current.', status: 409);

      await expectLater(
        c.read(outstandingAgreementsProvider.notifier).acceptAll(documents),
        throwsA(isA<ServerFailure>()),
      );
      expect(c.read(outstandingAgreementsProvider), hasLength(1));
    });
  });

  group('the screen', () {
    Future<void> pump(WidgetTester tester, List<AgreementDocument> documents) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final c = container();
      c.read(outstandingAgreementsProvider.notifier).seed(documents);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            theme: NexusTheme.light(),
            home: const OutstandingAgreementsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('names each document the way a reader would', (tester) async {
      await pump(tester, <AgreementDocument>[
        _doc(Agreement.terms, '2026-10-01'),
        _doc(Agreement.eula, '2026-09-19'),
      ]);

      expect(find.text('Before you carry on'), findsOneWidget);
      expect(find.text('Terms of Service'), findsOneWidget);
      expect(find.text('End User Licence Agreement'), findsOneWidget);
    });

    testWidgets('accepts everything it listed', (tester) async {
      await pump(tester, <AgreementDocument>[_doc(Agreement.terms, '2026-10-01')]);

      await tester.tap(find.text('Accept and carry on'));
      await tester.pumpAndSettle();

      expect(api.accepted.single.single.version, '2026-10-01');
    });

    testWidgets('shows a refusal and keeps the reader here', (tester) async {
      api.acceptFails = const ServerFailure('That version is no longer current.', status: 409);
      await pump(tester, <AgreementDocument>[_doc(Agreement.terms, 'stale')]);

      await tester.tap(find.text('Accept and carry on'));
      await tester.pumpAndSettle();

      expect(find.text('That version is no longer current.'), findsOneWidget);
      expect(find.byType(OutstandingAgreementsScreen), findsOneWidget);
    });

    testWidgets('offers signing out as the only other answer', (tester) async {
      await pump(tester, <AgreementDocument>[_doc(Agreement.terms, '2026-10-01')]);

      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();

      expect(auth.signOuts, 1);
    });
  });
}
