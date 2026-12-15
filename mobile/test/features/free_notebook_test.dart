import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/api/api_failure.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/router/app_router.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/auth/application/session_controller.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';
import 'package:smartshop/features/auth/domain/app_user.dart';

import '../support/fake_api.dart';

/// The owner's 2026-12-14 decisions in the app: a trial counter on Home, and after the trial the
/// debt notebook (customers tab) stays open while the till, products and home are locked.
void main() {
  late FakeApi api;
  late MemoryKeyValueStore disk;

  setUp(() {
    api = FakeApi();
    disk = MemoryKeyValueStore();
    api.on('GET /dashboard', dashboardOk());
    api.on('GET /subscription', subscriptionOk());
    api.on('GET /customers', const FakeResponse(200, {'data': []}));
  });

  group('session and routing', () {
    ProviderContainer container() {
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [keyValueStoreProvider.overrideWithValue(disk), httpAdapterProvider.overrideWithValue(api)],
      );
      addTearDown(c.dispose);
      return c;
    }

    Future<SessionState> settled(ProviderContainer c) async {
      c.read(sessionProvider);
      for (var i = 0; i < 50 && c.read(sessionProvider) is SessionRestoring; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      return c.read(sessionProvider);
    }

    test('after the trial, with the free notebook, the session stays signed in to the notebook', () async {
      disk.values[AuthRepository.tokenKey] = 'tok';
      api.on('GET /me', meOk(hasAccess: false, freeNotebook: true));

      final state = await settled(container());
      expect(state, isA<SignedIn>());
      final user = (state as SignedIn).user;
      expect(user.notebookOnly, isTrue);
      expect(landingFor(user), Routes.customers);
      expect(sessionRedirect(state, Uri.parse(Routes.login)), Routes.customers);
      // Every tab stays reachable: the locked ones show the notebook note instead.
      expect(sessionRedirect(state, Uri.parse(Routes.pos)), isNull);
    });

    test('a 403 with the free notebook mid-session keeps the session in the notebook', () async {
      disk.values[AuthRepository.tokenKey] = 'tok';
      api.on('GET /me', meOk());
      api.on(
        'GET /products',
        envelope(403, 'SUBSCRIPTION_EXPIRED', details: {'support_whatsapp': '970599000000', 'free_notebook': true}),
      );
      final c = container();
      expect(await settled(c), isA<SignedIn>());

      await expectLater(c.read(apiClientProvider).get('/products'), throwsA(isA<SubscriptionExpired>()));
      await Future<void>.delayed(Duration.zero);

      final state = c.read(sessionProvider);
      expect(state, isA<SignedIn>());
      expect((state as SignedIn).user.notebookOnly, isTrue);
      expect(disk.values[AuthRepository.tokenKey], 'tok');

      // A second locked call changes nothing.
      await expectLater(c.read(apiClientProvider).get('/products'), throwsA(isA<SubscriptionExpired>()));
      await Future<void>.delayed(Duration.zero);
      expect(identical(c.read(sessionProvider), state), isTrue);
    });

    test('an older server (no free notebook) still means the renewal screen only', () async {
      disk.values[AuthRepository.tokenKey] = 'tok';
      api.on('GET /me', meOk(hasAccess: false));

      expect(await settled(container()), isA<SubscriptionLapsed>());
    });
  });

  group('trial days left', () {
    AppUser user(String endsAt, {bool hasAccess = true}) =>
        AppUser.fromJson(userJson(hasAccess: hasAccess, trialEndsAt: endsAt));

    test('whole days rounded up while the trial runs, none after it or outside a trial', () {
      final now = DateTime.utc(2026, 12, 15, 10);
      expect(user('2027-01-14T10:00:00Z').trialDaysLeft(now), 30);
      expect(user('2026-12-15T11:00:00Z').trialDaysLeft(now), 1);
      expect(user('2026-12-15T09:00:00Z').trialDaysLeft(now), isNull);
      expect(user('2027-01-14T10:00:00Z', hasAccess: false).trialDaysLeft(now), isNull);
    });
  });

  group('screens', () {
    late List<Uri> opened;

    Future<void> pumpApp(WidgetTester tester, FakeResponse me) async {
      api.on('GET /me', me);
      opened = [];
      tester.view.physicalSize = const Size(1080, 2280);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            keyValueStoreProvider.overrideWithValue(MemoryKeyValueStore({AuthRepository.tokenKey: '1|tok'})),
            httpAdapterProvider.overrideWithValue(api),
          ],
          child: const SmartShopApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets('after the trial the app opens on the free notebook and locks the till', (tester) async {
      await pumpApp(tester, meOk(hasAccess: false, freeNotebook: true));

      expect(find.byKey(const Key('customers.notebookBanner')), findsOneWidget);
      expect(find.byKey(const Key('customers.add')), findsOneWidget);

      await tap(tester, find.byKey(const Key('nav.pos')));
      expect(find.byKey(const Key('notebook.locked')), findsOneWidget);
      // No price, plan or payment wording on the locked tab (Google Play payments policy).
      expect(find.textContaining('شيكل'), findsNothing);
      expect(find.textContaining('ادفع'), findsNothing);

      await tap(tester, find.byKey(const Key('notebook.open')));
      expect(find.byKey(const Key('customers.notebookBanner')), findsOneWidget);
      expect(opened, isEmpty);
    });

    testWidgets('Home counts down the trial days', (tester) async {
      final ends = DateTime.now().toUtc().add(const Duration(days: 9, hours: 12)).toIso8601String();
      await pumpApp(tester, meOk(trialEndsAt: ends));

      expect(find.byKey(const Key('home.trial')), findsOneWidget);
      expect(find.text('باقي 10 أيام من الفترة التجريبية'), findsOneWidget);
    });

    testWidgets('no counter once the store has a paid subscription', (tester) async {
      await pumpApp(tester, FakeResponse(200, {
        'user': {
          ...userJson(),
          'store': {...userJson()['store'] as Map<String, dynamic>, 'subscription_state': 'active'},
        },
        'meta': {'currency': 'ILS'},
      }));

      expect(find.byKey(const Key('home.trial')), findsNothing);
    });
  });
}
