import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';

import '../support/fake_api.dart';
import 'products_test.dart' show productJson;

Map<String, dynamic> _count({bool open = true, String kind = 'catch_up', bool goods = false, bool debts = false, int? invoiceId, String? sold}) => {
  'id': 7,
  'kind': kind,
  'status': open ? 'open' : 'closed',
  'gap_since': '2026-11-01',
  'goods_done': goods,
  'debts_done': debts,
  'settlement': open ? null : (invoiceId == null ? 'loss' : 'sales'),
  'sales_date': invoiceId == null ? null : '2026-11-19',
  'invoice_id': invoiceId,
  'sold_value': sold,
  'created_by': 1,
  'created_at': '2026-11-20T09:00:00.000000Z',
  'closed_at': null,
};

Map<String, dynamic> _summary({int counted = 0, int products = 3, String short = '0.00', String over = '0.00', int shortLines = 0}) => {
  'counted': counted,
  'products': products,
  'shortage_value': short,
  'shortage_cost': '0.00',
  'overage_value': over,
  'shortage_lines': shortLines,
  'overage_lines': 0,
  'missing_cost': 0,
};

Map<String, dynamic> _line(int id, String name, String before, String counted, String diff, String value) => {
  'product_id': id,
  'name': name,
  'unit': 'piece',
  'stock_before': before,
  'counted': counted,
  'difference': diff,
  'value': value,
  'treatment': null,
};

/// The way back for a store that sold for weeks without the app: Home points to it, the shelves
/// are counted product by product, and closing books the gap's sale.
void main() {
  late FakeApi api;

  Future<void> pumpApp(WidgetTester tester, {String role = 'owner'}) async {
    api.on('GET /me', meOk(role: role));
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
    // A lazy list builds only what is near the screen: scroll the page on top until it is there.
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(finder, 300, scrollable: find.byType(Scrollable).last);
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Map<String, dynamic> bodyOf(String route) {
    final data = api.requestsTo(route).last.data;
    return (data is String ? jsonDecode(data) : data) as Map<String, dynamic>;
  }

  setUp(() {
    api = FakeApi();
    api.on('GET /dashboard', dashboardOk());
    api.on('GET /subscription', subscriptionOk(state: 'trial', hasAccess: true));
  });

  testWidgets('a store idle for weeks is pointed to the way back from Home, and starts it', (tester) async {
    api.onSequence('GET /stock-counts/current', [
      const FakeResponse(200, {
        'stock_count': null,
        'summary': null,
        'last_sale_at': '2026-11-01T10:00:00+00:00',
        'idle_days': 19,
        'suggest_catch_up': true,
      }),
      FakeResponse(200, {'stock_count': _count(), 'summary': _summary(), 'idle_days': 0, 'suggest_catch_up': false}),
    ]);
    api.on('POST /stock-counts', FakeResponse(201, {'stock_count': _count(), 'summary': _summary(), 'differences': <Object>[]}));
    await pumpApp(tester);

    expect(find.text('صار لك 19 يوم ما سجّلت بيع'), findsOneWidget);
    await tap(tester, find.byKey(const Key('home.count')));

    expect(find.text('رجعت بعد انقطاع؟'), findsOneWidget);
    expect(find.textContaining('قبل 19 يوم'), findsOneWidget);
    await tap(tester, find.byKey(const Key('catchUp.start')));

    expect(bodyOf('POST /stock-counts'), {'kind': 'catch_up'});
    expect(api.requestsTo('POST /stock-counts').single.headers['Idempotency-Key'], isNotNull);
    for (final step in ['goods', 'count', 'debts', 'close']) {
      final finder = find.byKey(Key('catchUp.step.$step'));
      if (finder.evaluate().isEmpty) {
        await tester.scrollUntilVisible(finder, 300, scrollable: find.byType(Scrollable).last);
      }
      expect(finder, findsOneWidget, reason: step);
    }
  });

  testWidgets('counting a product sets its shelf stock and shows what is short', (tester) async {
    api.on('GET /stock-counts/current', FakeResponse(200, {'stock_count': _count(goods: true), 'summary': _summary(), 'idle_days': 0}));
    api.on(
      'GET /stock-counts/7/products',
      FakeResponse(200, {
        'data': [
          {'product': productJson(id: 1, name: 'رز', price: '5.00', stock: '40'), 'line': null},
          {'product': productJson(id: 2, name: 'سكر', stock: '8'), 'line': null},
        ],
        'meta': {'current_page': 1, 'last_page': 1, 'total': 2},
      }),
    );
    api.on(
      'POST /stock-counts/7/lines',
      FakeResponse(201, {
        'line': _line(1, 'رز', '40', '25', '-15', '75.00'),
        'product': productJson(id: 1, name: 'رز', price: '5.00', stock: '25'),
        'summary': _summary(counted: 1, short: '75.00', shortLines: 1),
      }),
    );
    await pumpApp(tester);
    await tap(tester, find.byKey(const Key('nav.more')));
    await tap(tester, find.byKey(const Key('more.count')));
    await tap(tester, find.byKey(const Key('catchUp.count')));

    expect(find.text('جُرد 0 من 3'), findsOneWidget);
    await tap(tester, find.byKey(const Key('count.row.1')));
    await tester.enterText(find.byKey(const Key('shelf.quantity')), '25');
    await tester.pumpAndSettle();
    expect(find.textContaining('ناقص'), findsWidgets);
    expect(find.textContaining('75.00'), findsWidgets);

    await tap(tester, find.byKey(const Key('shelf.save')));

    expect(bodyOf('POST /stock-counts/7/lines'), {'product_id': 1, 'counted': '25'});
    expect(find.text('جُرد 1 من 3'), findsOneWidget);
    // Counted: it leaves «not yet».
    expect(find.byKey(const Key('count.row.1')), findsNothing);
    expect(find.byKey(const Key('count.row.2')), findsOneWidget);
  });

  testWidgets('closing books the shortage as the gap sale, except what was lost', (tester) async {
    final summary = _summary(counted: 2, products: 2, short: '84.00', shortLines: 2);
    api.on('GET /stock-counts/current', FakeResponse(200, {'stock_count': _count(goods: true, debts: true), 'summary': summary, 'idle_days': 0}));
    api.on(
      'GET /stock-counts/7',
      FakeResponse(200, {
        'stock_count': _count(goods: true, debts: true),
        'summary': summary,
        'differences': [
          _line(1, 'رز', '40', '25', '-15', '75.00'),
          _line(3, 'كاسات', '8', '5', '-3', '9.00'),
        ],
      }),
    );
    api.on(
      'POST /stock-counts/7/close',
      FakeResponse(200, {
        'stock_count': _count(open: false, invoiceId: 31, sold: '75.00'),
        'summary': summary,
        'differences': <Object>[],
      }),
    );
    await pumpApp(tester);
    await tap(tester, find.byKey(const Key('nav.more')));
    await tap(tester, find.byKey(const Key('more.count')));
    await tap(tester, find.byKey(const Key('catchUp.close')));

    expect(find.textContaining('84.00'), findsWidgets);
    // The glasses broke: lost, not sold.
    await tap(tester, find.byKey(const Key('close.line.3')));
    expect(find.textContaining('75.00'), findsWidgets);
    expect(find.byKey(const Key('close.toBook')), findsOneWidget);

    await tap(tester, find.byKey(const Key('close.save')));
    await tap(tester, find.byKey(const Key('confirm.ok')));

    expect(bodyOf('POST /stock-counts/7/close'), {
      'settlement': 'sales',
      'loss_product_ids': [3],
    });
    expect(find.text('انتهى الجرد'), findsWidgets);
    expect(find.textContaining('#31'), findsOneWidget);
    expect(find.byKey(const Key('closed.invoice')), findsOneWidget);
  });

  testWidgets('an employee is never asked about counts', (tester) async {
    await pumpApp(tester, role: 'employee');
    expect(find.byKey(const Key('home.count')), findsNothing);
    expect(api.requestsTo('GET /stock-counts/current'), isEmpty);
    await tap(tester, find.byKey(const Key('nav.more')));
    expect(find.byKey(const Key('more.count')), findsNothing);
  });
}
