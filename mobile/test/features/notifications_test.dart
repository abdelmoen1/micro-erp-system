import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';
import 'package:smartshop/features/notifications/application/notice_planner.dart';
import 'package:smartshop/features/notifications/application/notice_runner.dart';
import 'package:smartshop/features/notifications/domain/notice_prefs.dart';
import 'package:smartshop/features/notifications/domain/store_alerts.dart';
import 'package:smartshop/l10n/app_localizations.dart';

import '../support/fake_api.dart';

/// 2026-11-29: phone notifications (morning summary, debts due, suppliers unpaid for a week, newly
/// low stock, subscription, unsent sales, held carts, end of day) and the «التنبيهات» screen.
void main() {
  final t = lookupAppLocalizations(const Locale('ar'));

  StoreAlerts alerts({
    List<Map<String, dynamic>> late = const [],
    List<int> lowIds = const [],
    bool money = true,
    String lifecycle = 'active',
    int daysLeft = 100,
  }) => StoreAlerts.fromJson(
    (alertsOk(
              money: money,
              debts: {
                'total_remaining': '3200.00',
                'customers': 12,
                'yesterday': {'added': '400.00', 'collected': '150.00', 'returned': '0.00', 'net': '250.00'},
                'due_today': {'count': 2, 'amount': '80.00'},
                'overdue': {'count': 5, 'amount': '900.00', 'customers': 4},
              },
              sales: {
                'yesterday': {'total': '1250.50', 'count': 37},
                'today': {'total': '980.00', 'count': 30, 'collected': '700.00', 'net_profit': '210.00'},
              },
              suppliers: {
                'owed_total': '5400.00',
                'owing_count': 3,
                'late_after_days': 7,
                'late_count': late.length,
                'late_amount': '0.00',
                'late': late,
              },
              stock: {
                'low_count': lowIds.length,
                'out_count': lowIds.isEmpty ? 0 : 1,
                'items': [
                  for (final id in lowIds) {'id': id, 'name': 'صنف $id'},
                ],
                'low_ids': lowIds,
              },
              subscription: {'state': 'active', 'lifecycle': lifecycle, 'days_left': daysLeft},
            ).body!
            as Map<String, dynamic>)['data']
        as Map<String, dynamic>,
  );

  NoticePlanner planner(DateTime now, {NoticeMemory? memory, NoticePrefs prefs = const NoticePrefs(), bool money = true}) =>
      NoticePlanner(t: t, prefs: prefs, memory: memory ?? NoticeMemory(), now: now, withMoney: money);

  group('morning', () {
    test('due from the chosen time, once a day, and skipped after the window', () {
      expect(planner(DateTime(2026, 11, 29, 7, 59)).morningDue, isFalse);
      expect(planner(DateTime(2026, 11, 29, 8, 0)).morningDue, isTrue);

      final memory = NoticeMemory();
      planner(DateTime(2026, 11, 29, 8, 10), memory: memory).morning(alerts());
      expect(planner(DateTime(2026, 11, 29, 9), memory: memory).morningDue, isFalse);
      expect(planner(DateTime(2026, 11, 30, 8, 1), memory: memory).morningDue, isTrue);

      final late = planner(DateTime(2026, 11, 29, 14, 30));
      expect(late.morningDue, isFalse);
      expect(late.morningMissed, isTrue);
      expect(planner(DateTime(2026, 11, 29, 6), prefs: const NoticePrefs(morningMinutes: 6 * 60)).morningDue, isTrue);
    });

    test('the owner gets the summary, debts due, late suppliers, new low stock and the subscription', () {
      final notices = planner(DateTime(2026, 11, 29, 8, 5)).morning(
        alerts(
          late: [
            {'id': 7, 'name': 'أبو خالد', 'balance': '500.00', 'days': 12},
          ],
          lowIds: [3],
          lifecycle: 'expiring',
          daysLeft: 3,
        ),
      );

      expect(notices.map((n) => n.kind), [
        NoticeKind.morning,
        NoticeKind.debtsDue,
        NoticeKind.suppliers,
        NoticeKind.lowStock,
        NoticeKind.subscription,
      ]);
      final summary = notices.first.body;
      expect(summary, contains('₪ 3,200.00'));
      expect(summary, contains('+₪ 250.00'));
      expect(summary, contains('₪ 1,250.50'));
      expect(summary, contains('₪ 5,400.00'));
      expect(notices[1].body, contains('₪ 900.00'));
      expect(notices[2].body, contains('أبو خالد'));
      expect(notices[2].body, contains('12'));
    });

    test('a turned-off kind stays quiet', () {
      final notices = planner(
        DateTime(2026, 11, 29, 8, 5),
        prefs: const NoticePrefs(disabled: {NoticeKind.morning, NoticeKind.debtsDue}),
      ).morning(alerts());
      expect(notices, isEmpty);
    });

    test('staff get the stock only', () {
      final notices = planner(DateTime(2026, 11, 29, 8, 5), money: false).morning(alerts(money: false, lowIds: [1, 2]));
      expect(notices.map((n) => n.kind), [NoticeKind.lowStock]);
    });
  });

  test('each late supplier is reminded once a week; a paid-up one starts over', () {
    final memory = NoticeMemory();
    final abuKhaled = {'id': 7, 'name': 'أبو خالد', 'balance': '500.00', 'days': 12};
    final noor = {'id': 8, 'name': 'النور', 'balance': '200.00', 'days': 9};

    List<NoticeKind> on(DateTime day, List<Map<String, dynamic>> late) =>
        planner(day, memory: memory).morning(alerts(late: late)).map((n) => n.kind).toList();

    expect(on(DateTime(2026, 11, 1, 8), [abuKhaled]), contains(NoticeKind.suppliers));
    expect(on(DateTime(2026, 11, 3, 8), [abuKhaled]), isNot(contains(NoticeKind.suppliers)));
    // A new late supplier is told about at once, without repeating the other.
    final withNoor = planner(DateTime(2026, 11, 4, 8), memory: memory).morning(alerts(late: [abuKhaled, noor]));
    final supplierNotice = withNoor.firstWhere((n) => n.kind == NoticeKind.suppliers);
    expect(supplierNotice.body, contains('النور'));
    expect(supplierNotice.body, isNot(contains('أبو خالد')));
    expect(on(DateTime(2026, 11, 8, 8), [abuKhaled, noor]), contains(NoticeKind.suppliers));
    // Paid up, then owed again: reminded at once.
    expect(on(DateTime(2026, 11, 9, 8), [noor]), isNot(contains(NoticeKind.suppliers)));
    expect(memory.suppliers.keys, [8]);
  });

  test('low stock names only products that went under since the last morning', () {
    final memory = NoticeMemory();
    List<PlannedNotice> on(int day, List<int> ids) =>
        planner(DateTime(2026, 11, day, 8), memory: memory).morning(alerts(lowIds: ids)).where((n) => n.kind == NoticeKind.lowStock).toList();

    expect(on(1, [1, 2]).single.body, contains('2'));
    expect(on(2, [1, 2]), isEmpty);
    expect(on(3, [1]), isEmpty);
    expect(on(4, [1, 2, 3]).single.lines.first, t.noticeLowStockNew(2));
  });

  test('evening: today\'s summary for the owner and held carts for everyone, once a day', () {
    final memory = NoticeMemory();
    final p = planner(DateTime(2026, 11, 29, 21, 5), memory: memory);
    expect(p.eveningSummaryDue, isTrue);
    expect(p.evening(alerts())!.body, contains('₪ 210.00'));
    expect(p.local(const LocalFacts(heldCarts: 2)).single.kind, NoticeKind.heldCarts);

    final again = planner(DateTime(2026, 11, 29, 22), memory: memory);
    expect(again.eveningSummaryDue, isFalse);
    expect(again.local(const LocalFacts(heldCarts: 2)), isEmpty);
    expect(planner(DateTime(2026, 11, 29, 20)).heldCartsDue, isFalse);
  });

  test('unsent sales: after 3 hours, then every 6 hours while they wait', () {
    final memory = NoticeMemory();
    final oldest = DateTime(2026, 11, 29, 9);
    List<PlannedNotice> at(int hour) =>
        planner(DateTime(2026, 11, 29, hour), memory: memory).local(LocalFacts(pending: 4, oldestPendingAt: oldest));

    expect(at(11), isEmpty);
    expect(at(12).single.body, contains('4'));
    expect(at(15), isEmpty);
    expect(at(18).single.kind, NoticeKind.unsynced);
    planner(DateTime(2026, 11, 29, 19), memory: memory).local(const LocalFacts());
    expect(memory.unsyncedAt, isNull);
  });

  group('runner', () {
    final owner = jsonEncode(userJson());

    test('asks the server only when a morning or evening notice is due, and saves what it showed', () async {
      final store = MemoryKeyValueStore({AuthRepository.tokenKey: '1|tok', AuthRepository.userKey: owner});
      final shown = <PlannedNotice>[];
      var calls = 0;
      NoticeRunner runner(DateTime now) => NoticeRunner(
        store: store,
        t: t,
        sink: _Sink(shown),
        clock: () => now,
        fetchAlerts: () async {
          calls++;
          return alerts();
        },
        localFacts: (_) async => const LocalFacts(),
      );

      await runner(DateTime(2026, 11, 29, 7)).run();
      expect(calls, 0);
      await runner(DateTime(2026, 11, 29, 8, 20)).run();
      expect(calls, 1);
      expect(shown.map((n) => n.kind), [NoticeKind.morning, NoticeKind.debtsDue]);
      await runner(DateTime(2026, 11, 29, 8, 50)).run();
      expect(calls, 1);
    });

    test('offline at the morning check: tried again at the next one', () async {
      final store = MemoryKeyValueStore({AuthRepository.tokenKey: '1|tok', AuthRepository.userKey: owner});
      final shown = <PlannedNotice>[];
      var online = false;
      NoticeRunner runner(DateTime now) => NoticeRunner(
        store: store,
        t: t,
        sink: _Sink(shown),
        clock: () => now,
        fetchAlerts: () async => online ? alerts() : throw Exception('offline'),
        localFacts: (_) async => const LocalFacts(),
      );

      await runner(DateTime(2026, 11, 29, 8, 5)).run();
      expect(shown, isEmpty);
      online = true;
      await runner(DateTime(2026, 11, 29, 8, 35)).run();
      expect(shown.first.kind, NoticeKind.morning);
    });

    test('signed out: nothing', () async {
      final shown = <PlannedNotice>[];
      await NoticeRunner(
        store: MemoryKeyValueStore(),
        t: t,
        sink: _Sink(shown),
        clock: () => DateTime(2026, 11, 29, 8, 5),
        fetchAlerts: () async => alerts(),
        localFacts: (_) async => const LocalFacts(heldCarts: 3),
      ).run();
      expect(shown, isEmpty);
    });
  });

  testWidgets('the bell shows what needs attention and opens it', (tester) async {
    final api = FakeApi()
      ..on('GET /me', meOk())
      ..on('GET /dashboard', dashboardOk())
      ..on(
        'GET /alerts',
        alertsOk(
          debts: {
            'total_remaining': '3200.00',
            'customers': 12,
            'yesterday': {'net': '0.00'},
            'due_today': {'count': 0, 'amount': '0.00'},
            'overdue': {'count': 5, 'amount': '900.00', 'customers': 4},
          },
          suppliers: {
            'owed_total': '5400.00',
            'owing_count': 3,
            'late_after_days': 7,
            'late_count': 1,
            'late_amount': '500.00',
            'late': [
              {'id': 7, 'name': 'أبو خالد', 'balance': '500.00', 'days': 12},
            ],
          },
        ),
      );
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

    final bell = find.byKey(const Key('header.alerts'));
    expect(find.descendant(of: bell, matching: find.text('2')), findsOneWidget);

    await tester.tap(bell);
    await tester.pumpAndSettle();
    expect(find.text(t.alertsTitle), findsWidgets);
    expect(find.byKey(const Key('alerts.overdue')), findsOneWidget);
    expect(find.text('₪ 3,200.00'), findsOneWidget);
    expect(find.text('₪ 5,400.00'), findsOneWidget);
    expect(find.byKey(const Key('alerts.supplier.7')), findsOneWidget);
    expect(find.text(t.alertsSupplierSince(12)), findsOneWidget);

    await tester.tap(find.byKey(const Key('alerts.settings')));
    await tester.pumpAndSettle();
    expect(find.text(t.noticeSettingsTitle), findsOneWidget);
    expect(find.byKey(const Key('notices.morning')), findsOneWidget);
    await tester.tap(find.byKey(const Key('notices.morning')));
    await tester.pumpAndSettle();
  });
}

class _Sink implements NoticeSink {
  _Sink(this.shown);

  final List<PlannedNotice> shown;

  @override
  Future<void> show(PlannedNotice notice) async => shown.add(notice);
}
