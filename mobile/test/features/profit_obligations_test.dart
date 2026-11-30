import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/money/fixed_point.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';
import 'package:smartshop/features/customers/domain/customer.dart';
import 'package:smartshop/features/customers/presentation/record_payment_screen.dart';
import 'package:smartshop/l10n/app_localizations.dart';

import '../support/fake_api.dart';

/// 2026-11-28: net profit on Home, «الالتزامات» in More, the account a transfer repayment
/// arrived on, and swiping between the tabs.
void main() {
  late FakeApi api;

  FakeResponse dashboard({Map<String, dynamic>? profit, List<Map<String, dynamic>>? moneyIn}) => FakeResponse(200, {
    'data': {
      'summary': {'total_sales': '156.00', 'invoices_count': 3},
      'sales': {'total': '156.00', 'cash': '114.00', 'credit': '42.00'},
      'payments': {'today': '20.00'},
      'collections': {
        'at_sale': '114.00',
        'debt_repayments': '20.00',
        'total': '134.00',
        'refunded': '0.00',
        'net': '134.00',
      },
      'debts': {'total_remaining': '22.00'},
      'customers': {'with_outstanding_debts': 2},
      'profit': profit,
      'money_in': moneyIn,
      'recent_invoices': <Object>[],
    },
  });

  const profit = {
    'sales_profit': '58.00',
    'discounts': '2.00',
    'returns_profit': '6.00',
    'obligations': '40.00',
    'net': '10.00',
    'uncosted_lines': 2,
  };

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
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  setUp(() => api = FakeApi());

  group('net profit on Home', () {
    testWidgets('replaces the collections tile and opens how it is made', (tester) async {
      api.on('GET /dashboard', dashboard(profit: profit));
      await pumpApp(tester);

      expect(find.byKey(const Key('home.collected')), findsNothing);
      expect(
        find.descendant(of: find.byKey(const Key('home.netProfit')), matching: find.text('10.00 ₪')),
        findsOneWidget,
      );
      expect(find.text('صافي ربح اليوم'), findsOneWidget);

      await tap(tester, find.byKey(const Key('home.netProfit')));
      expect(find.text('+ ₪ 58.00'), findsOneWidget);
      expect(find.text('− ₪ 2.00'), findsOneWidget);
      expect(find.text('− ₪ 6.00'), findsOneWidget);
      expect(find.text('− ₪ 40.00'), findsOneWidget);
      expect(find.byKey(const Key('profit.uncosted')), findsOneWidget);
      expect(find.textContaining('صنفان بيعا اليوم'), findsOneWidget);
      // The collections it replaced stay one tap away.
      await tester.scrollUntilVisible(find.byKey(const Key('profit.collections')), 200);
      expect(find.byKey(const Key('profit.collections')), findsOneWidget);
    });

    testWidgets('a loss reads as a loss', (tester) async {
      api.on('GET /dashboard', dashboard(profit: {...profit, 'net': '-25.50', 'uncosted_lines': 0}));
      await pumpApp(tester);

      expect(find.text('-25.50 ₪'), findsOneWidget);
      expect(find.text('خسارة بعد التكلفة والالتزامات'), findsOneWidget);
    });

    testWidgets('staff phones (no profit figure) keep the collections tile', (tester) async {
      api.on('GET /dashboard', dashboard());
      await pumpApp(tester, role: 'manager');

      expect(find.byKey(const Key('home.collected')), findsOneWidget);
      expect(find.byKey(const Key('home.netProfit')), findsNothing);
      expect(find.byKey(const Key('home.moneyIn')), findsNothing);
    });

    testWidgets('the owner sees where the money went: each method and account, sales and debts', (tester) async {
      api.on(
        'GET /dashboard',
        dashboard(
          profit: profit,
          moneyIn: [
            {
              'method': 'palpay',
              'account': {'id': 9, 'name': 'حساب المحل', 'identifier': '0599000000'},
              'sales': '20.00',
              'repayments': '40.00',
              'total': '60.00',
            },
            {'method': 'cash', 'account': null, 'sales': '10.00', 'repayments': '0.00', 'total': '10.00'},
            {'method': 'jawwal_pay', 'account': null, 'sales': '5.00', 'repayments': '0.00', 'total': '5.00'},
          ],
        ),
      );
      await pumpApp(tester);

      await tester.scrollUntilVisible(find.byKey(const Key('home.moneyIn')), 200);
      expect(find.text('التحصيل حسب الحساب'), findsOneWidget);
      expect(find.text('بال باي · حساب المحل'), findsOneWidget);
      expect(find.text('مبيعات ₪ 20.00 · ديون ₪ 40.00'), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('home.moneyIn.0')), matching: find.text('60.00 ₪')), findsOneWidget);
      expect(find.text('جوال باي · بدون حساب محدد'), findsOneWidget);
    });

    testWidgets('an account opens its balance and every movement; «كل الحسابات» lists them by period', (tester) async {
      api.on(
        'GET /dashboard',
        dashboard(
          profit: profit,
          moneyIn: [
            {
              'method': 'palpay',
              'account': {'id': 9, 'name': 'حساب المحل', 'identifier': '0599000000'},
              'sales': '300.00',
              'repayments': '0.00',
              'total': '300.00',
            },
          ],
        ),
      );
      final account = {
        'id': 9,
        'provider': 'palpay',
        'account_name': 'حساب المحل',
        'account_identifier': '0599000000',
        'opening_balance': '0.00',
        'balance': '180.00',
        'total_in': '300.00',
        'total_out': '120.00',
        'periods': {
          'today': {'in': '300.00', 'out': '120.00'},
          'this_week': {'in': '450.00', 'out': '120.00'},
          'this_month': {'in': '900.00', 'out': '500.00'},
        },
      };
      api.on('GET /receiving-accounts/9/movements', FakeResponse(200, {
        'data': {
          'account': account,
          'in': '300.00',
          'out': '120.00',
          'movements': [
            {'kind': 'supplier_payment', 'direction': 'out', 'id': 5, 'at': '2026-11-30T10:00:00Z', 'amount': '120.00', 'name': 'شركة الأمل', 'supplier_id': 3},
            {'kind': 'sale', 'direction': 'in', 'id': 41, 'at': '2026-11-30T08:00:00Z', 'amount': '300.00', 'name': null},
          ],
        },
      }));
      api.on('GET /receiving-accounts/summary', FakeResponse(200, {'data': [account]}));
      await pumpApp(tester);

      await tester.scrollUntilVisible(find.byKey(const Key('home.moneyIn')), 200);
      await tap(tester, find.byKey(const Key('home.moneyIn.0')));
      expect(find.descendant(of: find.byKey(const Key('account.balance')), matching: find.text('₪ 180.00')), findsOneWidget);
      expect(find.text('دفعة للمورد'), findsOneWidget);
      expect(find.text('شركة الأمل'), findsOneWidget);
      expect(find.text('−₪ 120.00'), findsNWidgets(2), reason: 'the period figure and the payment');
      expect(find.text('بيع · فاتورة #41'), findsOneWidget);
      expect(find.text('+₪ 300.00'), findsWidgets);

      // The week: asked of the server again for that period.
      await tap(tester, find.byKey(const Key('accounts.period.this_week')));
      expect(api.requestsTo('GET /receiving-accounts/9/movements').last.queryParameters['period'], 'this_week');
      await tap(tester, find.byType(BackButton));

      await tap(tester, find.byKey(const Key('home.accounts')));
      expect(find.descendant(of: find.byKey(const Key('accounts.balance.9')), matching: find.text('₪ 180.00')), findsOneWidget);
      expect(find.text('+₪ 300.00'), findsOneWidget);
      await tap(tester, find.byKey(const Key('accounts.period.this_month')));
      expect(find.text('+₪ 900.00'), findsOneWidget);
      expect(find.text('−₪ 500.00'), findsOneWidget);
    });
  });

  testWidgets('obligations: add the first one from More, then see its daily share', (tester) async {
    api.on('GET /dashboard', dashboard(profit: profit));
    api.onSequence('GET /obligations', [
      const FakeResponse(200, {'data': <Object>[]}),
      const FakeResponse(200, {
        'data': [
          {'id': 1, 'name': 'إيجار المحل', 'amount': '700.00', 'frequency': 'weekly', 'active': true},
        ],
      }),
    ]);
    api.on(
      'POST /obligations',
      const FakeResponse(201, {
        'data': {'id': 1},
      }),
    );
    await pumpApp(tester);

    await tap(tester, find.byKey(const Key('nav.more')));
    await tap(tester, find.byKey(const Key('more.obligations')));
    expect(find.text('لا التزامات بعد'), findsOneWidget);

    await tap(tester, find.text('إضافة التزام'));
    await tap(tester, find.byKey(const Key('ob.save')));
    expect(find.text('اكتب اسم الالتزام.'), findsOneWidget);
    expect(api.requestsTo('POST /obligations'), isEmpty);

    await tester.enterText(find.byKey(const Key('ob.name')), 'إيجار المحل');
    await tester.enterText(find.byKey(const Key('ob.amount')), '700');
    await tap(tester, find.byKey(const Key('ob.freq.weekly')));
    await tap(tester, find.byKey(const Key('ob.save')));

    expect(api.requestsTo('POST /obligations').single.data, {
      'name': 'إيجار المحل',
      'amount': '700.00',
      'frequency': 'weekly',
      'active': true,
    });
    expect(find.byKey(const Key('ob.row.1')), findsOneWidget);
    expect(find.text('حصة اليوم ₪ 100.00'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const Key('ob.dailyTotal')), matching: find.text('₪ 100.00')),
      findsOneWidget,
    );
  });

  group('debt repayment', () {
    const customer = Customer(
      id: 4,
      name: 'أبو محمد',
      phone: '0599123456',
      balance: Money.cents(10000),
      creditLimit: Money.cents(50000),
    );

    Future<void> pumpPayment(WidgetTester tester) async {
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
          child: const MaterialApp(
            locale: Locale('ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RecordPaymentScreen(customer: customer, remaining: Money.cents(10000)),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a transfer names the account it arrived on, then the done mark plays', (tester) async {
      api.on(
        'GET /receiving-accounts',
        const FakeResponse(200, {
          'data': [
            {
              'id': 9,
              'provider': 'palpay',
              'account_name': 'حساب المحل',
              'account_identifier': '0599000000',
              'active': true,
            },
          ],
        }),
      );
      api.on(
        'POST /customers/4/debts/pay-all',
        const FakeResponse(201, {
          'data': {'payment_group_id': 'g', 'debts_count': 1, 'total_paid': '100.00', 'remaining_after': '0.00'},
        }),
      );
      await pumpPayment(tester);

      // PalPay is the default method, and the store has one PalPay account: it is filled in.
      expect(api.requestsTo('GET /receiving-accounts').first.queryParameters['provider'], 'palpay');
      expect(find.descendant(of: find.byKey(const Key('payment.account')), matching: find.text('حساب المحل')), findsOneWidget);
      expect(find.text('تغيير'), findsOneWidget);

      await tap(tester, find.byKey(const Key('payment.confirm')));
      expect(api.requestsTo('POST /customers/4/debts/pay-all').single.data, {
        'method': 'palpay',
        'receiving_account_id': 9,
      });
      expect(find.text('استُلمت ₪ 100.00'), findsOneWidget);
      expect(find.byKey(const Key('payment.doneAccount')), findsOneWidget);
    });

    testWidgets('cash hides the account and never sends one', (tester) async {
      api.on(
        'POST /customers/4/debts/pay-all',
        const FakeResponse(201, {
          'data': {'payment_group_id': 'g', 'debts_count': 1, 'total_paid': '100.00', 'remaining_after': '0.00'},
        }),
      );
      await pumpPayment(tester);

      await tap(tester, find.text('نقداً'));
      expect(find.byKey(const Key('payment.account')), findsNothing);
      await tap(tester, find.byKey(const Key('payment.confirm')));
      expect(api.requestsTo('POST /customers/4/debts/pay-all').single.data, {'method': 'cash'});
    });

    testWidgets('a transfer cannot be recorded without its account: «تأكيد» opens the picker', (tester) async {
      api.on(
        'GET /receiving-accounts',
        const FakeResponse(200, {
          'data': [
            {'id': 9, 'provider': 'palpay', 'account_name': 'حساب المحل', 'account_identifier': '0599000000', 'active': true},
            {'id': 10, 'provider': 'palpay', 'account_name': 'حساب البيت', 'account_identifier': '0599111111', 'active': true},
          ],
        }),
      );
      api.on(
        'POST /customers/4/debts/pay-all',
        const FakeResponse(201, {
          'data': {'payment_group_id': 'g', 'debts_count': 1, 'total_paid': '100.00', 'remaining_after': '0.00'},
        }),
      );
      await pumpPayment(tester);

      // Two accounts: none is chosen for the cashier.
      expect(find.text('اختر الحساب (مطلوب)'), findsOneWidget);
      await tap(tester, find.byKey(const Key('payment.confirm')));
      expect(api.requestsTo('POST /customers/4/debts/pay-all'), isEmpty);
      expect(find.text('حساب البيت'), findsOneWidget, reason: 'the picker opened');

      await tap(tester, find.text('حساب البيت'));
      await tap(tester, find.byKey(const Key('payment.confirm')));
      expect(api.requestsTo('POST /customers/4/debts/pay-all').single.data, {'method': 'palpay', 'receiving_account_id': 10});
    });
  });

  testWidgets('a swipe moves along the bar: right to the customers, left back home', (tester) async {
    api.on('GET /dashboard', dashboard(profit: profit));
    api.on('GET /customers', const FakeResponse(200, {'data': <Object>[]}));
    await pumpApp(tester);
    expect(find.byKey(const Key('home.today')), findsOneWidget);

    // In Arabic the bar reads right to left: a swipe to the right shows the next tab.
    await tester.fling(find.byKey(const Key('home.today')), const Offset(400, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('customers.query')), findsOneWidget);

    // From the list area: a text field keeps its own sideways drag (moving the cursor).
    await tester.flingFrom(const Offset(180, 520), const Offset(-300, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home.today')), findsOneWidget);
    expect(find.byKey(const Key('customers.query')), findsNothing);
  });
}
