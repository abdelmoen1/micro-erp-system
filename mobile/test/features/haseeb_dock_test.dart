import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/assistant/presentation/assistant_consent.dart';
import 'package:smartshop/features/assistant/presentation/assistant_screen.dart';
import 'package:smartshop/features/assistant/presentation/haseeb_dock.dart';
import 'package:smartshop/features/assistant/presentation/haseeb_mascot.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';

import '../support/fake_api.dart';

/// 2.0: «حسيب» floats over the tabs, offers help after half a minute alone, and opens the assistant.
void main() {
  late FakeApi api;

  final dock = find.byKey(const Key('haseeb.dock'));
  final offer = find.text('بدك مساعدة بهالخطوة؟');

  setUp(() {
    api = FakeApi();
    api.on('GET /me', meOk());
    api.on('GET /dashboard', dashboardOk());
    HaseebDock.resetVisit();
  });

  // He blinks and floats for ever, so the screen never settles: step time forward instead.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<void> pumpApp(WidgetTester tester, {bool assistantOn = true}) async {
    if (assistantOn) {
      api.on(
        'GET /assistant',
        const FakeResponse(200, {
          'data': {'enabled': true, 'daily_limit': 80},
        }),
      );
    }
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          // Already agreed to the assistant sending data to Google (assistant_consent_test.dart asks).
          keyValueStoreProvider.overrideWithValue(
            MemoryKeyValueStore({AuthRepository.tokenKey: '1|tok', assistantConsentKey(1): '2026-12-21T00:00:00Z'}),
          ),
          httpAdapterProvider.overrideWithValue(api),
        ],
        child: const SmartShopApp(),
      ),
    );
    await settle(tester);
  }

  HaseebMood mood(WidgetTester tester) =>
      tester.widget<HaseebMascot>(find.descendant(of: dock, matching: find.byType(HaseebMascot))).mood;

  testWidgets('he waits in the corner on the tabs and steps aside at the till', (tester) async {
    await pumpApp(tester);
    expect(dock, findsOneWidget);
    expect(mood(tester), HaseebMood.idle);
    expect(tester.getCenter(dock).dx, lessThan(180), reason: 'the end corner: the left in Arabic');
    expect(find.bySemanticsLabel('افتح حسيب'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav.pos')));
    await settle(tester);
    expect(dock, findsNothing, reason: 'the till keeps its whole screen');

    await tester.tap(find.byKey(const Key('nav.customers')));
    await settle(tester);
    expect(dock, findsOneWidget);
  });

  testWidgets('not there when this shop has no assistant', (tester) async {
    await pumpApp(tester, assistantOn: false);
    expect(dock, findsNothing);
  });

  testWidgets('after half a minute alone he gets bored and offers help; the offer opens the chat', (tester) async {
    await pumpApp(tester);
    await tester.pump(const Duration(seconds: 20));
    expect(offer, findsNothing);

    // A touch is a sign of life: the half minute starts again.
    final touch = await tester.startGesture(const Offset(180, 300));
    await touch.cancel();
    await settle(tester);
    await tester.pump(const Duration(seconds: 20));
    await settle(tester);
    expect(offer, findsNothing);

    await tester.pump(const Duration(seconds: 11));
    await settle(tester);
    expect(offer, findsOneWidget);
    expect(mood(tester), HaseebMood.bored);

    await tester.tap(offer);
    await settle(tester);
    expect(find.byType(AssistantScreen), findsOneWidget);
  });

  testWidgets('a tap on him opens the chat; his ✕ keeps the offer away for the visit', (tester) async {
    await pumpApp(tester);
    await tester.tap(dock);
    await settle(tester);
    expect(find.byType(AssistantScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(AssistantScreen))).pop();
    await settle(tester);

    await tester.pump(const Duration(seconds: 31));
    await settle(tester);
    expect(offer, findsOneWidget);
    await tester.tap(find.byKey(const Key('haseeb.offer.close')));
    await settle(tester);
    expect(offer, findsNothing);
    expect(mood(tester), HaseebMood.idle);

    await tester.pump(const Duration(seconds: 61));
    await settle(tester);
    expect(offer, findsNothing);
  });

  testWidgets('dragged to the other edge, he stays there across tabs', (tester) async {
    await pumpApp(tester);
    final start = tester.getCenter(dock);
    await tester.drag(dock, const Offset(260, -200));
    await settle(tester);
    final moved = tester.getCenter(dock);
    expect(moved.dx, greaterThan(300), reason: 'snapped to the right edge');
    expect(moved.dy, lessThan(start.dy - 150));

    await tester.tap(find.byKey(const Key('nav.products')));
    await settle(tester);
    expect(tester.getCenter(dock), moved);
  });
}
