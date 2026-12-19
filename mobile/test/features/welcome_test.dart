import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/auth/presentation/welcome_flow.dart';

import '../support/fake_api.dart';

/// The four welcome steps a phone sees once, before its first sign-in.
void main() {
  late FakeApi api;
  late MemoryKeyValueStore disk;

  setUp(() {
    api = FakeApi();
    disk = MemoryKeyValueStore();
  });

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

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('a new phone walks the four steps; «ابدأ» opens sign-in and the steps never come back', (tester) async {
    await pumpApp(tester);
    expect(find.byKey(const Key('welcome')), findsOneWidget);
    expect(find.byKey(const Key('login.id')), findsNothing);
    expect(find.text('بيع أسرع على الكاشير'), findsOneWidget);
    expect(find.bySemanticsLabel('الخطوة 1 من 4'), findsOneWidget);

    await tapKey(tester, 'welcome.next');
    expect(find.text('دفتر الديون على جوالك'), findsOneWidget);
    expect(find.bySemanticsLabel('الخطوة 2 من 4'), findsOneWidget);
    await tapKey(tester, 'welcome.next');
    await tapKey(tester, 'welcome.next');
    expect(find.text('يكمّل لو قطع النت'), findsOneWidget);
    expect(find.text('ابدأ'), findsOneWidget, reason: 'the last step starts instead of «التالي»');

    await tapKey(tester, 'welcome.next');
    expect(find.byKey(const Key('welcome')), findsNothing);
    expect(find.byKey(const Key('login.id')), findsOneWidget);
    expect(disk.values[welcomeSeenKey], '1');
  });

  testWidgets('«تخطي» goes straight to sign-in', (tester) async {
    await pumpApp(tester);
    await tapKey(tester, 'welcome.skip');
    expect(find.byKey(const Key('login.id')), findsOneWidget);
    expect(disk.values[welcomeSeenKey], '1');
  });

  testWidgets('a swipe moves between the steps too', (tester) async {
    await pumpApp(tester);
    // RTL: the next step comes in from the left.
    await tester.drag(find.byKey(const Key('welcome.pages')), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('دفتر الديون على جوالك'), findsOneWidget);
  });

  testWidgets('a phone that saw them opens on sign-in', (tester) async {
    disk.values[welcomeSeenKey] = '1';
    await pumpApp(tester);
    expect(find.byKey(const Key('welcome')), findsNothing);
    expect(find.byKey(const Key('login.id')), findsOneWidget);
  });
}
