import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';
import 'package:smartshop/features/home/dashboard.dart';

import '../support/fake_api.dart';

/// «مبيعات اليوم» is what the day sold less what customers brought back: a return comes off the
/// green card's figure, and a line under it says by how much (unless the eye hides amounts).
void main() {
  late FakeApi api;

  Map<String, dynamic> dashboard({required String sales, required String returns, String? net}) => {
    'data': {
      'summary': {'total_sales': sales, 'net_sales': ?net, 'invoices_count': 2},
      'sales': {'total': sales, 'cash': sales, 'credit': '0.00'},
      'payments': {'today': '0.00'},
      'collections': {'at_sale': sales, 'debt_repayments': '0.00', 'total': sales, 'refunded': returns, 'net': sales},
      'returns': {'count': returns == '0.00' ? 0 : 1, 'total': returns, 'refunded': returns},
      'purchases': null,
      'debts': {'total_remaining': '0.00'},
      'customers': {'with_outstanding_debts': 0},
      'insights': {
        'low_stock': {'count': 0},
      },
      'recent_invoices': <Object>[],
    },
  };

  Future<void> pumpApp(WidgetTester tester) async {
    api.on('GET /me', meOk());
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

  String textOf(WidgetTester tester, Key key) =>
      tester.widgetList<Text>(find.descendant(of: find.byKey(key), matching: find.byType(Text), matchRoot: true)).map((t) => t.data).join();

  setUp(() => api = FakeApi());

  group('the figures', () {
    test('take the server\'s net sales', () {
      final today = TodayDashboard.fromJson(dashboard(sales: '250.00', returns: '30.00', net: '220.00')['data'] as Map<String, dynamic>);
      expect(today.totalSales, '250.00');
      expect(today.netSales, '220.00');
      expect(today.hasReturns, isTrue);

      final week = SalesSummary.fromJson(dashboard(sales: '900.00', returns: '45.50', net: '854.50')['data'] as Map<String, dynamic>);
      expect(week.total, '900.00');
      expect(week.net, '854.50');
      expect(week.returns, '45.50');
    });

    test('an older server without net_sales: sales less returns here', () {
      final today = TodayDashboard.fromJson(dashboard(sales: '250.00', returns: '30.00')['data'] as Map<String, dynamic>);
      expect(today.netSales, '220.00');

      final none = SalesSummary.fromJson(dashboard(sales: '80.00', returns: '0.00')['data'] as Map<String, dynamic>);
      expect(none.net, '80.00');
      expect(none.hasReturns, isFalse);
    });
  });

  testWidgets('a return comes off today\'s sales, and the card says by how much', (tester) async {
    api.on('GET /dashboard', FakeResponse(200, dashboard(sales: '30.00', returns: '15.00', net: '15.00')));
    await pumpApp(tester);

    expect(textOf(tester, const Key('home.totalSales')), contains('15.00'));
    expect(textOf(tester, const Key('home.salesReturns')), 'بعد خصم مرتجعات ₪ 15.00 من ₪ 30.00');

    // The eye hides every amount, the returns line too.
    await tester.tap(find.byKey(const Key('home.today.eye')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home.salesReturns')), findsNothing);
  });

  testWidgets('a day without returns shows the sales alone', (tester) async {
    api.on('GET /dashboard', FakeResponse(200, dashboard(sales: '30.00', returns: '0.00', net: '30.00')));
    await pumpApp(tester);

    expect(textOf(tester, const Key('home.totalSales')), contains('30.00'));
    expect(find.byKey(const Key('home.salesReturns')), findsNothing);
  });
}
