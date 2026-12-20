import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';
import 'package:smartshop/features/auth/presentation/welcome_flow.dart';

import '../support/fake_api.dart';

/// Guest mode: «جرّب التطبيق بمحل تجريبي» opens a sample shop the server filled with a month of
/// data; real-shop settings are hidden, and «أنشئ متجري» deletes the sample and goes to sign-up.
void main() {
  late FakeApi api;
  late MemoryKeyValueStore disk;

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [keyValueStoreProvider.overrideWithValue(disk), httpAdapterProvider.overrideWithValue(api)],
        child: const SmartShopApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  setUp(() {
    api = FakeApi()
      ..on('GET /dashboard', dashboardOk())
      ..on('GET /subscription', subscriptionOk(state: 'trial', hasAccess: true));
    disk = MemoryKeyValueStore({welcomeSeenKey: '1'});
  });

  testWidgets('a visitor opens the sample shop from sign-in, without an account', (tester) async {
    api.on(
      'POST /guest',
      FakeResponse(201, {'message': 'أهلاً بك في متجر التجربة', 'user': userJson(guest: true), 'token': '9|guest'}),
    );
    await pumpApp(tester);

    expect(find.text('جرّب التطبيق بمحل تجريبي'), findsOneWidget);
    await tap(tester, 'login.guest');

    expect(api.requestsTo('POST /guest'), hasLength(1));
    expect(await disk.read(AuthRepository.tokenKey), '9|guest');
    expect(find.byKey(const Key('banner.guest')), findsOneWidget);
    expect(find.text('أهلاً بك في المحل التجريبي'), findsOneWidget, reason: 'the guide card speaks to the guest');
  });

  testWidgets('a busy server says so under the button', (tester) async {
    api.on(
      'POST /guest',
      const FakeResponse(503, {
        'message': 'التجربة مزدحمة الآن، حاول بعد قليل أو أنشئ متجرك مباشرة.',
        'code': 'GUEST_BUSY',
      }),
    );
    await pumpApp(tester);
    await tap(tester, 'login.guest');
    expect(find.byKey(const Key('banner.guest')), findsNothing);
    expect(find.textContaining('التجربة مزدحمة الآن'), findsOneWidget);
  });

  testWidgets('in the sample shop «المزيد» hides the real-shop settings; «أنشئ متجري» ends it and opens sign-up', (tester) async {
    disk = MemoryKeyValueStore({AuthRepository.tokenKey: '9|guest', welcomeSeenKey: '1'});
    api
      ..on('GET /me', meOk(guest: true))
      ..on('POST /logout', const FakeResponse(200, {'message': 'انتهت التجربة'}));
    await pumpApp(tester);
    await tap(tester, 'nav.more');

    for (final key in ['more.staff', 'more.phone', 'more.password', 'more.subscription', 'more.support', 'more.deleteAccount', 'more.logout']) {
      expect(find.byKey(Key(key)), findsNothing, reason: key);
    }
    expect(find.byKey(const Key('more.guide')), findsOneWidget);
    expect(find.byKey(const Key('more.sales')), findsOneWidget);

    await tap(tester, 'more.guestCreate');
    expect(find.text('جاهز لمحلك الحقيقي؟'), findsOneWidget);
    await tap(tester, 'guest.leave.confirm');

    expect(api.requestsTo('POST /logout'), hasLength(1), reason: 'the server deletes the sample shop');
    expect(await disk.read(AuthRepository.tokenKey), isNull);
    expect(find.byKey(const Key('register.storeName')), findsOneWidget);
  });
}
