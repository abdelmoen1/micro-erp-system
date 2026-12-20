import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/money/fixed_point.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';
import 'package:smartshop/features/goods/domain/goods.dart';

import '../support/fake_api.dart';

/// «تسجيل بضاعة»: three steps, totals computed for the person, the server told only what was typed.
void main() {
  late FakeApi api;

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

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.pumpAndSettle();
  }

  Future<void> addCarton(WidgetTester tester, String name, String barcode, String cartons, String size, String sell) async {
    await tap(tester, find.byKey(const Key('goods.manual')));
    await type(tester, 'goodsItem.name', name);
    await type(tester, 'goodsItem.barcode', barcode);
    await type(tester, 'goodsItem.cartons', cartons);
    await type(tester, 'goodsItem.pack', size);
    await type(tester, 'goodsItem.sell', sell);
    await tap(tester, find.byKey(const Key('goodsItem.save')));
  }

  setUp(() {
    api = FakeApi();
    api.on('GET /dashboard', dashboardOk());
    api.on('GET /subscription', subscriptionOk(state: 'trial', hasAccess: true));
    api.on('GET /products', const FakeResponse(200, {'data': []}));
    api.on('GET /suppliers', const FakeResponse(200, {'data': []}));
  });

  test('a carton line multiplies by cartons, a weighed line by the kilo, half up', () {
    const carton = GoodsLine(name: 'كولا', kind: GoodsKind.carton, sellingPrice: '3.50', cartons: 4, packSize: 24);
    final priced = carton.withPrices(buy: Money.parse('60.00'), carton: Money.parse('72.00'));
    expect(priced.total, Money.parse('240.00'));
    expect(priced.pieceCost, Money.parse('2.50'));
    expect(priced.cartonPriceOk, isTrue);
    expect(carton.withPrices(carton: Money.parse('3.00')).cartonPriceOk, isFalse, reason: 'the piece price in the wrong field');
    expect(carton.pieces, 96);

    final kilos = GoodsLine(name: 'لوز', kind: GoodsKind.weight, sellingPrice: '40.00', kilos: Quantity.parse('0.333'));
    expect(kilos.withPrices(buy: Money.parse('28.50')).total, Money.parse('9.49'));
  });

  test('loose pieces of an opened carton cost their share of the carton, half up', () {
    const line = GoodsLine(name: 'كولا', kind: GoodsKind.carton, sellingPrice: '3.50', cartons: 2, packSize: 24, loosePieces: 5);
    final priced = line.withPrices(buy: Money.parse('60.00'), carton: Money.parse('72.00'));
    expect(priced.pieces, 53);
    expect(priced.total, Money.parse('132.50'));
    expect(priced.toApi(), containsPair('loose_pieces', 5));
    expect(priced.toApi(), containsPair('cartons', 2));
    const whole = GoodsLine(name: 'كولا', kind: GoodsKind.carton, sellingPrice: '3.50', cartons: 2, packSize: 24);
    expect(whole.toApi().containsKey('loose_pieces'), isFalse, reason: 'sent only when there are some');
  });

  test('a line by the case counts every carton in the cases and is priced per case, like the server', () {
    const line = GoodsLine(
      name: 'كولا',
      kind: GoodsKind.carton,
      sellingPrice: '3.50',
      cases: 2,
      caseSize: 12,
      cartons: 3,
      packSize: 24,
      loosePieces: 5,
    );
    final priced = line.withPrices(buy: Money.parse('600.00'), carton: Money.parse('72.00'));
    expect(priced.byCase, isTrue);
    expect(priced.allCartons, 27);
    expect(priced.pieces, 653);
    expect(priced.total, Money.parse('1360.42'), reason: 'same half-up figure as PurchaseTest');
    expect(priced.pieceCost, Money.parse('2.08'));
    final body = priced.toApi();
    expect(body, containsPair('cases', 2));
    expect(body, containsPair('case_size', 12));
    expect(body, containsPair('cartons', 3), reason: 'only the cartons outside a case');
    expect(body, containsPair('case_price', '600.00'));
    expect(body.containsKey('buy_price'), isFalse);
    expect(priced.toLocalProduct(-1), containsPair('case_size', 12));

    const carton = GoodsLine(name: 'كولا', kind: GoodsKind.carton, sellingPrice: '3.50', cartons: 3, packSize: 24, caseSize: 12);
    expect(carton.byCase, isFalse, reason: 'no whole case came');
    expect(carton.withPrices(buy: Money.parse('60.00')).toApi().containsKey('cases'), isFalse);
  });

  testWidgets('goods by the case: cases, cartons per case and cartons outside; the price asked is per case', (tester) async {
    api.on('POST /purchases', const FakeResponse(201, {
      'data': {
        'id': 2,
        'supplier': {'id': 7, 'name': 'التاج مول'},
        'total': '1360.42',
        'paid': '0.00',
        'remaining': '1360.42',
        'lines': 1,
        'at': '2026-12-08T08:00:00Z',
      },
    }));
    await pumpApp(tester);
    await tap(tester, find.byKey(const Key('nav.products')));
    await tap(tester, find.byKey(const Key('products.add')));

    await tap(tester, find.byKey(const Key('goods.manual')));
    expect(find.byKey(const Key('goodsItem.cases')), findsNothing, reason: 'closed until the delivery comes by the case');
    await type(tester, 'goodsItem.name', 'كولا علبة');
    await type(tester, 'goodsItem.barcode', '6251234567890');
    await tap(tester, find.byKey(const Key('goodsItem.byCase')));
    expect(find.text('كراتين برا الطرد'), findsOneWidget);
    await type(tester, 'goodsItem.cases', '2');
    await type(tester, 'goodsItem.pack', '24');
    await type(tester, 'goodsItem.sell', '3.50');
    await tap(tester, find.byKey(const Key('goodsItem.save')));
    expect(find.text('اكتب كم كرتونة في الطرد'), findsOneWidget);

    await type(tester, 'goodsItem.caseSize', '12');
    await type(tester, 'goodsItem.cartons', '3');
    await type(tester, 'goodsItem.loose', '5');
    expect(find.text('653 قطعة'), findsOneWidget);
    await tap(tester, find.byKey(const Key('goodsItem.save')));
    expect(find.text('2 طرد، 27 كرتونة، 653 قطعة'), findsOneWidget);

    await tap(tester, find.byKey(const Key('goods.toSupplier')));
    expect(find.text('سعر الطرد'), findsOneWidget);
    await type(tester, 'goods.supplier', 'التاج مول');
    await type(tester, 'goods.buyPrice.0', '600');
    await type(tester, 'goods.cartonPrice.0', '72');
    expect(find.text('₪ 1,360.42'), findsWidgets, reason: 'the line and the invoice total');
    await tap(tester, find.byKey(const Key('goods.save')));

    expect(find.byKey(const Key('goods.invoice')), findsOneWidget);
    final line = ((api.requestsTo('POST /purchases').single.data as Map)['lines'] as List).single as Map;
    expect(line, containsPair('cases', 2));
    expect(line, containsPair('case_size', 12));
    expect(line, containsPair('cartons', 3));
    expect(line, containsPair('loose_pieces', 5));
    expect(line, containsPair('case_price', '600.00'));
    expect(line.containsKey('buy_price'), isFalse);
  });

  testWidgets('extra pieces from an opened carton: counted with the cartons, or alone; a full carton is refused', (tester) async {
    await pumpApp(tester);
    await tap(tester, find.byKey(const Key('nav.products')));
    await tap(tester, find.byKey(const Key('products.add')));

    await tap(tester, find.byKey(const Key('goods.manual')));
    await type(tester, 'goodsItem.name', 'كولا علبة');
    await type(tester, 'goodsItem.barcode', '6251234567890');
    await type(tester, 'goodsItem.cartons', '2');
    await type(tester, 'goodsItem.pack', '24');
    await type(tester, 'goodsItem.loose', '24');
    await type(tester, 'goodsItem.sell', '3.50');
    await tap(tester, find.byKey(const Key('goodsItem.save')));
    expect(find.text('هذا العدد كرتونة أو أكثر؛ زِد عدد الكراتين بدلاً منه.'), findsOneWidget);

    await type(tester, 'goodsItem.loose', '5');
    expect(find.text('53 قطعة'), findsOneWidget);
    await tap(tester, find.byKey(const Key('goodsItem.save')));
    expect(find.text('2 كرتونة + 5 قطعة، 53 قطعة'), findsOneWidget);

    await tap(tester, find.byKey(const Key('goods.manual')));
    await type(tester, 'goodsItem.name', 'عصير');
    await type(tester, 'goodsItem.barcode', '6251234567807');
    await type(tester, 'goodsItem.pack', '12');
    await type(tester, 'goodsItem.sell', '2.00');
    await tap(tester, find.byKey(const Key('goodsItem.save')));
    expect(find.text('اكتب رقم صحيح'), findsOneWidget, reason: 'no cartons and no pieces is nothing');
    await type(tester, 'goodsItem.loose', '7');
    await tap(tester, find.byKey(const Key('goodsItem.save')));
    expect(find.text('0 كرتونة + 7 قطعة، 7 قطعة'), findsOneWidget);
  });

  testWidgets('two steps, then the invoice: prices on the supplier step, nothing paid at saving', (tester) async {
    api.on('POST /purchases', const FakeResponse(201, {
      'data': {
        'id': 1,
        'supplier': {'id': 7, 'name': 'التاج مول'},
        'total': '718.00',
        'paid': '0.00',
        'remaining': '718.00',
        'lines': 3,
        'at': '2026-10-31T08:00:00Z',
      },
    }));
    await pumpApp(tester);
    await tap(tester, find.byKey(const Key('nav.products')));
    await tap(tester, find.byKey(const Key('products.add')));

    await tap(tester, find.byKey(const Key('goods.manual')));
    await type(tester, 'goodsItem.name', 'كولا علبة');
    await type(tester, 'goodsItem.cartons', '4');
    await type(tester, 'goodsItem.pack', '24');
    await type(tester, 'goodsItem.sell', '3.50');
    await tap(tester, find.byKey(const Key('goodsItem.save')));
    expect(find.text('اكتب رقم الباركود'), findsOneWidget, reason: 'a carton needs its barcode');
    await type(tester, 'goodsItem.barcode', '6251234567890');
    await tap(tester, find.byKey(const Key('goodsItem.save')));
    expect(find.text('4 كرتونة، 96 قطعة'), findsOneWidget);

    await addCarton(tester, 'حليب', '6251234567807', '3', '12', '6.50');

    await tap(tester, find.byKey(const Key('goods.manual')));
    await tap(tester, find.byKey(const Key('goodsItem.kind.weight')));
    expect(find.byKey(const Key('goodsItem.barcode')), findsNothing, reason: 'a weighed item has no barcode');
    await type(tester, 'goodsItem.name', 'لوز نيء');
    await type(tester, 'goodsItem.kilos', '10');
    await type(tester, 'goodsItem.sell', '40');
    await tap(tester, find.byKey(const Key('goodsItem.save')));

    await tap(tester, find.byKey(const Key('goods.toSupplier')));
    await tap(tester, find.byKey(const Key('goods.save')));
    expect(find.text('اكتب اسم المورد'), findsOneWidget);
    expect(api.requestsTo('POST /purchases'), isEmpty);

    await type(tester, 'goods.supplier', 'التاج مول');
    await type(tester, 'goods.buyPrice.0', '60');
    await type(tester, 'goods.cartonPrice.0', '3');
    await type(tester, 'goods.buyPrice.1', '66');
    await type(tester, 'goods.cartonPrice.1', '75');
    await type(tester, 'goods.buyPrice.2', '28');
    expect(find.byKey(const Key('goods.cartonPrice.2')), findsNothing);
    expect(find.text('₪ 718.00'), findsOneWidget);

    await tap(tester, find.byKey(const Key('goods.save')));
    await tester.ensureVisible(find.byKey(const Key('goods.cartonPrice.0'), skipOffstage: false));
    await tester.pumpAndSettle();
    expect(find.text('أعلى من سعر القطعة'), findsOneWidget);
    await type(tester, 'goods.cartonPrice.0', '72');
    await tap(tester, find.byKey(const Key('goods.save')));

    expect(find.byKey(const Key('goods.invoice')), findsOneWidget);
    expect(find.text('التاج مول'), findsOneWidget);
    expect(find.text('₪ 718.00'), findsOneWidget);
    expect(find.text('لوز نيء'), findsOneWidget);

    final body = api.requestsTo('POST /purchases').single.data as Map<String, dynamic>;
    expect(body['supplier_name'], 'التاج مول');
    expect(body.containsKey('paid_amount'), isFalse);
    expect(body.containsKey('total'), isFalse, reason: 'the server computes it');
    final lines = body['lines'] as List<dynamic>;
    expect(lines[0], containsPair('barcode', '6251234567890'));
    expect(lines[0], containsPair('buy_price', '60.00'));
    expect(lines[0], containsPair('carton_price', '72.00'));
    expect(lines[2], containsPair('quantity', '10.000'));
    expect((lines[2] as Map).containsKey('barcode'), isFalse);
    expect((lines[2] as Map).containsKey('carton_price'), isFalse);

    await tap(tester, find.byKey(const Key('goods.finish')));
    expect(find.byKey(const Key('goods.invoice')), findsNothing);
  });

  testWidgets('the supplier page holds the products and the payments; a product opens only its invoice', (tester) async {
    api.on('GET /suppliers', const FakeResponse(200, {
      'data': [
        {'id': 7, 'name': 'التاج مول', 'phone': null, 'balance': '318.00'},
      ],
    }));
    api.on('GET /suppliers/7', const FakeResponse(200, {
      'data': {
        'id': 7,
        'name': 'التاج مول',
        'phone': null,
        'balance': '318.00',
        'products': [
          {'id': 3, 'name': 'كولا علبة', 'unit': 'piece', 'total': '240.00'},
        ],
        'payments': [
          {'id': 1, 'at': '2026-10-30T09:00:00Z', 'by': 'أبو محمد', 'amount': '100.00', 'method': 'cash'},
        ],
      },
    }));
    api.on('GET /suppliers/7/products/3', const FakeResponse(200, {
      'data': {
        'supplier': {'id': 7, 'name': 'التاج مول'},
        'product': {'id': 3, 'name': 'كولا علبة', 'unit': 'piece'},
        'invoices': [
          {'id': 1, 'invoice_id': 12, 'at': '2026-10-30T08:00:00Z', 'by': 'أبو محمد', 'quantity': '96', 'cartons': 4, 'pack_size': 24, 'buy_price': '60.00', 'total': '240.00'},
        ],
      },
    }));
    api.on('POST /suppliers/7/payments', const FakeResponse(201, {'data': {'balance': '218.00'}}));

    await pumpApp(tester);
    await tap(tester, find.byKey(const Key('nav.more')));
    await tap(tester, find.byKey(const Key('more.suppliers')));
    await tap(tester, find.byKey(const Key('suppliers.row.7')));

    expect(find.descendant(of: find.byKey(const Key('supplier.balance')), matching: find.text('₪ 318.00')), findsOneWidget);
    expect(find.byKey(const Key('supplier.product.3')), findsOneWidget);
    expect(find.byKey(const Key('supplier.payment.0')), findsOneWidget);

    await tap(tester, find.byKey(const Key('supplier.product.3')));
    expect(find.byKey(const Key('supplier.invoice.12')), findsOneWidget);
    expect(find.text('₪ 60.00'), findsOneWidget);
    expect(find.text('96'), findsOneWidget);
    expect(find.byKey(const Key('supplier.pay')), findsNothing, reason: 'payments are on the supplier page');
    expect(find.byKey(const Key('supplier.payment.0')), findsNothing);
    await tap(tester, find.byType(BackButton));

    await tap(tester, find.byKey(const Key('supplier.payment.0')));
    expect(find.text('طريقة الدفع'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tap(tester, find.byKey(const Key('supplier.pay')));
    await type(tester, 'supplier.amount', '500');
    await tap(tester, find.byKey(const Key('supplier.savePayment')));
    expect(find.text('أكبر من المبلغ اللي عليك'), findsOneWidget);

    await type(tester, 'supplier.amount', '100');
    await tap(tester, find.byKey(const Key('goods.method.cash')));
    await tap(tester, find.byKey(const Key('supplier.savePayment')));

    final body = api.requestsTo('POST /suppliers/7/payments').single.data as Map<String, dynamic>;
    expect(body, {'amount': '100.00', 'method': 'cash'});
  });

  testWidgets('a transfer to the supplier names the account it left, and shows what stays in it', (tester) async {
    api.on('GET /suppliers', const FakeResponse(200, {
      'data': [{'id': 7, 'name': 'التاج مول', 'balance': '318.00', 'status': 'active'}],
    }));
    api.on('GET /suppliers/7', const FakeResponse(200, {
      'data': {'id': 7, 'name': 'التاج مول', 'balance': '318.00', 'status': 'active', 'products': [], 'returns': [], 'payments': []},
    }));
    // Two PalPay accounts: the owner has to say which one paid.
    api.on('GET /receiving-accounts', const FakeResponse(200, {
      'data': [
        {'id': 21, 'provider': 'palpay', 'account_name': 'حساب المحل', 'account_identifier': '0599000001', 'active': true},
        {'id': 22, 'provider': 'palpay', 'account_name': 'حساب أبو أحمد', 'account_identifier': '0599000002', 'active': true},
      ],
    }));
    api.on('GET /receiving-accounts/summary', const FakeResponse(200, {
      'data': [
        {'id': 21, 'provider': 'palpay', 'account_name': 'حساب المحل', 'account_identifier': '0599000001', 'opening_balance': '0.00', 'balance': '250.00', 'periods': {}},
        {'id': 22, 'provider': 'palpay', 'account_name': 'حساب أبو أحمد', 'account_identifier': '0599000002', 'opening_balance': '0.00', 'balance': '40.00', 'periods': {}},
      ],
    }));
    api.on('POST /suppliers/7/payments', const FakeResponse(201, {'data': {'balance': '218.00'}}));

    await pumpApp(tester);
    await tap(tester, find.byKey(const Key('nav.more')));
    await tap(tester, find.byKey(const Key('more.suppliers')));
    await tap(tester, find.byKey(const Key('suppliers.row.7')));
    await tap(tester, find.byKey(const Key('supplier.pay')));
    await type(tester, 'supplier.amount', '100');

    // PalPay is the default: confirming without an account opens the picker.
    await tap(tester, find.byKey(const Key('supplier.savePayment')));
    expect(api.requestsTo('POST /suppliers/7/payments'), isEmpty);
    expect(find.text('اختر الحساب الذي خرجت منه الدفعة'), findsOneWidget);
    await tap(tester, find.byKey(const Key('rx.account.22')));

    final body = api.requestsTo('POST /suppliers/7/payments').single.data as Map<String, dynamic>;
    expect(body, {'amount': '100.00', 'method': 'palpay', 'receiving_account_id': 22});
  });

  testWidgets('the account picked shows its balance after the payment', (tester) async {
    api.on('GET /suppliers', const FakeResponse(200, {
      'data': [{'id': 7, 'name': 'التاج مول', 'balance': '318.00', 'status': 'active'}],
    }));
    api.on('GET /suppliers/7', const FakeResponse(200, {
      'data': {'id': 7, 'name': 'التاج مول', 'balance': '318.00', 'status': 'active', 'products': [], 'returns': [], 'payments': []},
    }));
    api.on('GET /receiving-accounts', const FakeResponse(200, {
      'data': [{'id': 21, 'provider': 'palpay', 'account_name': 'حساب المحل', 'account_identifier': '0599000001', 'active': true}],
    }));
    api.on('GET /receiving-accounts/summary', const FakeResponse(200, {
      'data': [{'id': 21, 'provider': 'palpay', 'account_name': 'حساب المحل', 'account_identifier': '0599000001', 'opening_balance': '0.00', 'balance': '250.00', 'periods': {}}],
    }));

    await pumpApp(tester);
    await tap(tester, find.byKey(const Key('nav.more')));
    await tap(tester, find.byKey(const Key('more.suppliers')));
    await tap(tester, find.byKey(const Key('suppliers.row.7')));
    await tap(tester, find.byKey(const Key('supplier.pay')));

    // One PalPay account: chosen at once.
    expect(find.text('حساب المحل'), findsOneWidget);
    await type(tester, 'supplier.amount', '100');
    expect(find.descendant(of: find.byKey(const Key('supplier.accountAfter')), matching: find.text('₪ 150.00')), findsOneWidget);
    await type(tester, 'supplier.amount', '300');
    expect(find.text('الدفعة أكبر من رصيد الحساب في التطبيق. تأكّد من الحساب.'), findsOneWidget);
  });

  FakeResponse stockValue(String cost, String selling, {int missing = 0}) => FakeResponse(200, {
    'data': {'cost_value': cost, 'selling_value': selling, 'products_count': 12, 'missing_cost_count': missing},
  });

  testWidgets('the store room shows what the goods are worth, and the figure drops after a refresh', (tester) async {
    api.on('GET /products/stock-value', stockValue('12480.50', '15930.00', missing: 3));
    await pumpApp(tester);
    await tap(tester, find.byKey(const Key('nav.products')));

    expect(find.textContaining('قيمة البضاعة في المخزن'), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('products.stockValue.cost')), matching: find.text('₪ 12,480.50')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('products.stockValue.selling')), matching: find.text('₪ 15,930.00')), findsOneWidget);
    expect(find.byKey(const Key('products.stockValue.missing')), findsOneWidget);

    api.on('GET /products/stock-value', stockValue('12400.00', '15830.00'));
    await tester.fling(find.byType(ListView).first, const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('products.stockValue.cost')), matching: find.text('₪ 12,400.00')), findsOneWidget);
    expect(find.byKey(const Key('products.stockValue.missing')), findsNothing);
  });

  testWidgets('staff never see the stock value', (tester) async {
    api.on('GET /products/stock-value', stockValue('100.00', '150.00'));
    api.on('GET /me', meOk(role: 'employee'));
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
    await tap(tester, find.byKey(const Key('nav.products')));

    expect(find.byKey(const Key('products.stockValue')), findsNothing);
    expect(api.requestsTo('GET /products/stock-value'), isEmpty);
  });
}
