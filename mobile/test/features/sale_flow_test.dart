import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';
import 'package:smartshop/features/clothing/presentation/receive_model_screen.dart';
import 'package:smartshop/features/goods/presentation/goods_flow.dart';
import 'package:smartshop/features/goods/presentation/goods_item_screen.dart';
import 'package:smartshop/features/sale/presentation/checkout_screen.dart';
import 'package:smartshop/features/sale/presentation/receipt_screen.dart';
import 'package:smartshop/features/scanner/application/lookup_controller.dart' show cameraPermissionsProvider, barcodeCameraFactoryProvider;
import 'package:smartshop/features/scanner/application/scan_cue.dart';
import 'package:smartshop/features/scanner/domain/barcode_camera.dart';

import '../support/fake_api.dart';
import 'products_test.dart' show productJson;
import 'scan_cue_test.dart' show CountingBeep;
import 'scanner_test.dart' show FakeCamera, FakePermissions;

/// S2 sale flow on the hi-fi designs: M-02 cart + weight sheet, M-04 checkout, M-05 picker,
/// M-06 receipt + void, against a faked API.
const milkCode = '6223000456789';
const almondCode = '2900000004123';

FakeResponse lookup(Map<String, dynamic> product) => FakeResponse(200, {'data': product});

final milk = productJson(id: 7, name: 'حليب طويل الأجل 1 لتر', barcode: milkCode, price: '6.50', stock: '40');
final almonds = productJson(id: 9, name: 'لوز نيء', barcode: almondCode, unit: 'kg', price: '60.00', stock: '5.200');

Map<String, dynamic> customerJson({int id = 1, String name = 'أبو محمد', String balance = '0.00', String? limit}) => {
  'id': id,
  'name': name,
  'phone': '0599123456',
  'address': null,
  'notes': null,
  'credit_limit': limit,
  'debts_count': 0,
  'balance': balance,
};

/// A 201 from POST /sales, shaped like InvoiceResource.
FakeResponse saleCreated({
  String total = '19.50',
  String paid = '19.50',
  String debt = '0.00',
  String discount = '0.00',
  Map<String, dynamic>? customer,
  String status = 'active',
  List<String> flags = const [],
}) => FakeResponse(201, {
  'message': 'تم حفظ عملية البيع بنجاح.',
  'data': {
    'id': 9001,
    'status': status,
    'total_amount': total,
    'discount_amount': discount,
    'paid_amount': paid,
    'debt_amount': debt,
    'payment_method': paid == '0.00' ? null : 'cash',
    'items': [
      {'item_name': 'حليب طويل الأجل 1 لتر', 'unit': 'piece', 'quantity': '3', 'unit_price': '6.50', 'line_total': '19.50'},
    ],
    'customer': customer,
    'seller': {'id': 1, 'name': 'Demo owner'},
    'created_at': '2026-10-20T08:14:03.000000Z',
    'voided_at': status == 'voided' ? '2026-10-20T08:20:00.000000Z' : null,
    'voided_by_name': status == 'voided' ? 'Demo owner' : null,
    'void_reason': status == 'voided' ? 'خطأ في الإدخال' : null,
  },
  'flags': flags,
  'warnings': [
    if (flags.contains('NEGATIVE_STOCK'))
      {'code': 'NEGATIVE_STOCK', 'product_id': 7, 'name': 'حليب طويل الأجل 1 لتر', 'balance_after': '-1'},
  ],
});

void main() {
  late FakeApi api;
  late MemoryKeyValueStore disk;
  late FakePermissions permissions;
  late List<FakeCamera> cameras;
  late CountingBeep beep;
  late ScanCue cue;

  /// [businessType]: the kind of shop the signed-in store is (2.0), grocery when left out.
  Future<void> pumpApp(WidgetTester tester, {String role = 'employee', String? businessType}) async {
    if (businessType == null) {
      api.on('GET /me', meOk(role: role));
    } else {
      final user = userJson(role: role);
      api.on('GET /me', FakeResponse(200, {
        'user': {...user, 'store': {...user['store'] as Map<String, dynamic>, 'business_type': businessType}},
        'meta': {'currency': 'ILS'},
      }));
    }
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 72, bottom: 144);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          keyValueStoreProvider.overrideWithValue(disk),
          scanCueProvider.overrideWithValue(cue),
          httpAdapterProvider.overrideWithValue(api),
          cameraPermissionsProvider.overrideWithValue(permissions),
          barcodeCameraFactoryProvider.overrideWithValue(() {
            final c = FakeCamera();
            cameras.add(c);
            return c;
          }),
        ],
        child: const SmartShopApp(),
      ),
    );
    await tester.pumpAndSettle();
    if (role != 'employee') {
      await tester.tap(find.byKey(const Key('nav.pos')));
      await tester.pumpAndSettle();
    }
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  bool scannerOpen() => find.byKey(const Key('saleScan.panel')).evaluate().isNotEmpty;

  /// «مسح» opens the sale scanner once; it stays open and every read goes into the cart panel.
  Future<void> scan(WidgetTester tester, String code) async {
    if (!scannerOpen()) await tap(tester, 'cart.scan');
    cameras.last.read(code);
    await tester.pumpAndSettle();
  }

  String textOf(WidgetTester tester, String key) =>
      tester.widget<Text>(find.descendant(of: find.byKey(Key(key)), matching: find.byType(Text))).data!;

  /// The checkout total sits at the top of the list; scroll back to it before reading.
  Future<String> checkoutTotal(WidgetTester tester) async {
    await tester.scrollUntilVisible(find.byKey(const Key('checkout.total')), -200, scrollable: find.byType(Scrollable).first);
    return textOf(tester, 'checkout.total');
  }

  Map<String, dynamic> lastSaleBody() => api.requestsTo('POST /sales').last.data as Map<String, dynamic>;

  setUp(() {
    api = FakeApi();
    disk = MemoryKeyValueStore({AuthRepository.tokenKey: '1|tok'});
    permissions = FakePermissions(CameraPermission.granted);
    cameras = [];
    beep = CountingBeep();
    cue = ScanCue(beep: beep, haptic: () async {}, minGap: Duration.zero);
    api.on('GET /dashboard', dashboardOk());
    // The store has one PalPay account: checkout fills it in, as on a real phone.
    api.on('GET /receiving-accounts', const FakeResponse(200, {'data': [{'id': 9, 'provider': 'palpay', 'account_name': 'حساب المحل', 'account_identifier': '0599000000', 'active': true}]}));
  });

  group('M-02 cart', () {
    testWidgets('a scan adds a line; the same barcode inside 1.5 s is ignored', (tester) async {
      api.on('GET /products/lookup', lookup(milk));
      await pumpApp(tester);
      expect(find.text('امسح أول صنف لتبدأ'), findsOneWidget);

      await scan(tester, milkCode);
      expect(find.byKey(const Key('cart.feedback.added')), findsOneWidget);
      expect(find.text('₪ 6.50'), findsWidgets);

      // The camera repeats the same code many times a second: counted once, silently.
      await scan(tester, milkCode);
      await scan(tester, milkCode);
      expect(find.byKey(const Key('cart.feedback.duplicate')), findsNothing);
      expect(api.requestsTo('GET /products/lookup'), hasLength(1));
      expect((beep.plays, cue.pulses.value), (1, 1), reason: 'one beep and one frame pulse for the counted read only');
      expect(textOf(tester, 'cart.qty.7'), '1');
      expect(scannerOpen(), isTrue, reason: 'the camera stays open between products');

      await tap(tester, 'cart.inc.7');
      await tap(tester, 'cart.inc.7');
      expect(tester.widget<Text>(find.descendant(of: find.byKey(const Key('cart.qty.7')), matching: find.byType(Text))).data, '3');
      expect(tester.widget<Text>(find.descendant(of: find.byKey(const Key('cart.total')), matching: find.byType(Text))).data, '₪ 19.50');
    });

    testWidgets('a kg product opens the weight sheet; 0.750 kg × 60.00 = 45.00', (tester) async {
      api.on('GET /products/lookup', lookup(almonds));
      await pumpApp(tester);

      await scan(tester, almondCode);
      expect(find.text('أدخل الوزن'), findsOneWidget);
      for (final key in ['0', '.', '7', '5', '0', '9']) {
        await tester.tap(find.byKey(Key('key.$key')));
        await tester.pump();
      }
      // The fourth decimal is refused at the keypad.
      expect(find.text('0.750'), findsOneWidget);
      await tap(tester, 'weight.confirm');

      expect(find.byKey(const Key('cart.feedback.weighedAdded')), findsOneWidget);
      expect(tester.widget<Text>(find.descendant(of: find.byKey(const Key('cart.total')), matching: find.byType(Text))).data, '₪ 45.00');
    });

    testWidgets('an unknown barcode offers search by name; nothing is added', (tester) async {
      api.on('GET /products/lookup', envelope(404, 'NOT_FOUND'));
      await pumpApp(tester);

      await scan(tester, '6290000000017');
      expect(find.byKey(const Key('cart.feedback.unknown')), findsOneWidget);
      expect(find.text('6290000000017'), findsOneWidget);
      expect(find.text('امسح أول صنف لتبدأ'), findsOneWidget);
      expect((beep.plays, cue.pulses.value), (0, 0), reason: 'no success cue for a code that matched nothing');
    });
  });

  group('M-04 checkout', () {
    Future<void> toCheckout(WidgetTester tester, {String role = 'employee'}) async {
      api.on('GET /products/lookup', lookup(milk));
      await pumpApp(tester, role: role);
      await scan(tester, milkCode);
      await tap(tester, 'cart.inc.7');
      await tap(tester, 'cart.inc.7');
      await tap(tester, 'cart.checkout');
      expect(find.byType(CheckoutScreen), findsOneWidget);
    }

    testWidgets('cash sale: no prices sent, receipt, then a new empty cart', (tester) async {
      await toCheckout(tester);
      api.on('POST /sales', saleCreated());

      expect(find.text('مدفوع بالكامل — لا دين'), findsOneWidget);
      await tap(tester, 'checkout.confirm');

      expect(lastSaleBody(), {
        'items': [
          {'product_id': 7, 'quantity': '3'},
        ],
        'paid_amount': '19.50',
        'payment_method': 'palpay', // PalPay is selected by default
        'receiving_account_id': 9,
      });
      expect(api.requestsTo('POST /sales').single.headers['Idempotency-Key'], isNotNull);
      expect(find.byType(ReceiptScreen), findsOneWidget);
      expect(find.text('تم البيع'), findsOneWidget);
      expect(find.byKey(const Key('receipt.void')), findsNothing, reason: 'employees cannot void');

      await tap(tester, 'receipt.newSale');
      expect(find.text('امسح أول صنف لتبدأ'), findsOneWidget);
    });

    testWidgets('a discount at the till: 19.50 becomes 19.00, it is sent and printed on the invoice', (tester) async {
      await toCheckout(tester);
      expect(find.byKey(const Key('checkout.discount')), findsNothing, reason: 'closed until the cashier asks');
      await tap(tester, 'checkout.addDiscount');
      // Only the round total a tenth or less below the sum is offered: 19.00, not 15.00 or 10.00.
      expect(find.byKey(const Key('checkout.roundTo.15.00')), findsNothing);
      await tap(tester, 'checkout.roundTo.19.00');

      expect(await checkoutTotal(tester), '₪ 19.00');
      expect(find.byKey(const Key('checkout.totalBeforeDiscount')), findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(const Key('checkout.discountRow')), 200, scrollable: find.byType(Scrollable).first);
      expect(find.byKey(const Key('checkout.discountRow')), findsOneWidget);
      expect(find.text('مدفوع بالكامل — لا دين'), findsOneWidget);

      api.on('POST /sales', saleCreated(total: '19.00', paid: '19.00', discount: '0.50'));
      await tap(tester, 'checkout.confirm');
      expect(lastSaleBody(), {
        'items': [
          {'product_id': 7, 'quantity': '3'},
        ],
        'discount_amount': '0.50',
        'paid_amount': '19.00',
        'payment_method': 'palpay',
        'receiving_account_id': 9,
      });

      expect(find.byType(ReceiptScreen), findsOneWidget);
      expect(find.byKey(const Key('receipt.discount')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('receipt.discount')), matching: find.text('₪ 0.50')), findsOneWidget);
      expect(find.text('₪ 19.50'), findsOneWidget, reason: 'the subtotal before the discount');
      expect(tester.widget<Text>(find.byKey(const Key('receipt.total'))).data, '₪ 19.00');
    });

    testWidgets('a discount as large as the sale is stopped locally; closing the field drops it', (tester) async {
      await toCheckout(tester);
      await tap(tester, 'checkout.addDiscount');
      await tester.enterText(find.byKey(const Key('checkout.discount')), '19.50');
      await tester.pumpAndSettle();
      expect(await checkoutTotal(tester), '₪ 19.50', reason: 'an impossible discount takes nothing off');
      await tap(tester, 'checkout.confirm');
      expect(find.text('الخصم لازم يكون أقل من مجموع الفاتورة.'), findsOneWidget);
      expect(api.requestsTo('POST /sales'), isEmpty);

      await tester.enterText(find.byKey(const Key('checkout.discount')), '2');
      await tester.pumpAndSettle();
      expect(await checkoutTotal(tester), '₪ 17.50');
      await tap(tester, 'checkout.removeDiscount');
      expect(await checkoutTotal(tester), '₪ 19.50');

      api.on('POST /sales', saleCreated());
      await tap(tester, 'checkout.confirm');
      expect(lastSaleBody().containsKey('discount_amount'), isFalse);
    });

    testWidgets('partial without a customer is stopped locally (UI-AC-03)', (tester) async {
      await toCheckout(tester);
      await tap(tester, 'checkout.mode.partial');
      await tester.enterText(find.byKey(const Key('checkout.paid')), '20');
      await tester.pumpAndSettle();
      await tap(tester, 'checkout.confirm');

      // The default method's note (PalPay) sits above it: scroll it into view.
      await tester.scrollUntilVisible(find.byKey(const Key('checkout.customerError')), 120, scrollable: find.byType(Scrollable).first);
      expect(find.byKey(const Key('checkout.customerError')), findsOneWidget);
      expect(find.text('أدخل مبلغاً أكبر من صفر، بخانتين عشريتين كحد أقصى.'), findsNothing);
      expect(find.text('المدفوع يساوي الإجمالي أو يزيد عليه. اختر «مدفوع كامل» بدلاً من «جزئي».'), findsOneWidget);
      expect(api.requestsTo('POST /sales'), isEmpty);
    });

    testWidgets('employee over the credit limit: restriction, confirm is off (D-26)', (tester) async {
      await toCheckout(tester);
      api.on('GET /customers', FakeResponse(200, {'data': [customerJson(balance: '90.00', limit: '100.00')]}));
      await tap(tester, 'checkout.mode.credit');
      await tap(tester, 'checkout.pickCustomer');
      await tap(tester, 'picker.customer.1');

      expect(find.byKey(const Key('checkout.limitBlocked')), findsOneWidget);
      expect(tester.widget<FilledButton>(find.byKey(const Key('checkout.confirm'))).onPressed, isNull);
    });

    testWidgets('owner over the limit: explicit override sends confirm_over_limit and is noted', (tester) async {
      await toCheckout(tester, role: 'owner');
      api.on('GET /customers', FakeResponse(200, {'data': [customerJson(balance: '90.00', limit: '100.00')]}));
      await tap(tester, 'checkout.mode.credit');
      await tap(tester, 'checkout.pickCustomer');
      await tap(tester, 'picker.customer.1');
      expect(find.byKey(const Key('checkout.limitWarning')), findsOneWidget);

      await tap(tester, 'checkout.confirm');
      expect(find.text('تأكيد تجاوز سقف الدين'), findsOneWidget);
      expect(api.requestsTo('POST /sales'), isEmpty, reason: 'the warning button never sends the sale');

      api.on('POST /sales', saleCreated(paid: '0.00', debt: '19.50', customer: customerJson()));
      await tap(tester, 'override.confirm');

      expect(lastSaleBody()['confirm_over_limit'], isTrue);
      expect(lastSaleBody()['customer_id'], 1);
      expect(find.byType(ReceiptScreen), findsOneWidget);
      await tester.scrollUntilVisible(find.textContaining('تم تجاوز سقف دين'), 200, scrollable: find.byType(Scrollable).first);
      expect(find.textContaining('تم تجاوز سقف دين'), findsOneWidget);
    });

    testWidgets('offline: nothing sent twice; the retry reuses the same Idempotency-Key', (tester) async {
      await toCheckout(tester);
      api.offline('POST /sales');
      await tap(tester, 'checkout.confirm');
      await tester.scrollUntilVisible(find.byKey(const Key('checkout.submit.offline')), 200, scrollable: find.byType(Scrollable).first);
      expect(find.byKey(const Key('checkout.submit.offline')), findsOneWidget);
      final firstKey = api.requestsTo('POST /sales').single.headers['Idempotency-Key'];

      api
        ..restore('POST /sales')
        ..on('POST /sales', saleCreated());
      await tap(tester, 'checkout.confirm');

      final keys = api.requestsTo('POST /sales').map((r) => r.headers['Idempotency-Key']).toList();
      expect(keys, [firstKey, firstKey]);
      expect(find.byType(ReceiptScreen), findsOneWidget);
    });

    testWidgets('the price under the camera: + and − by a shekel, then sent as this sale\'s unit_price', (tester) async {
      api.on('GET /products/lookup', lookup(milk));
      await pumpApp(tester);
      await scan(tester, milkCode);
      // The price controls open under the line's price (compact cart rows, UX pass 2026-12).
      await tap(tester, 'cart.more.7');
      expect(textOf(tester, 'price.value.7'), '₪ 6.50');
      expect(find.byKey(const Key('price.edited.7')), findsNothing);

      await tap(tester, 'price.inc.7');
      await tap(tester, 'price.inc.7');
      await tap(tester, 'price.dec.7');
      expect(textOf(tester, 'price.value.7'), '₪ 7.50');
      expect(find.byKey(const Key('price.edited.7')), findsOneWidget);
      await tap(tester, 'cart.inc.7');
      await tap(tester, 'cart.inc.7');
      expect(textOf(tester, 'price.value.7'), '₪ 7.50', reason: 'the set price stays when the quantity changes');

      await tap(tester, 'cart.checkout');
      expect(await checkoutTotal(tester), '₪ 22.50');
      api.on('POST /sales', saleCreated(total: '22.50', paid: '22.50'));
      await tap(tester, 'checkout.confirm');
      expect(lastSaleBody(), {
        'items': [
          {'product_id': 7, 'quantity': '3', 'unit_price': '7.50'},
        ],
        'paid_amount': '22.50',
        'payment_method': 'palpay',
        'receiving_account_id': 9,
      });
    });

    testWidgets('on the invoice before confirming: a typed price, back to the usual one, then the discount still applies', (tester) async {
      await toCheckout(tester);
      await tester.tap(find.text('عرض الأصناف'));
      await tester.pumpAndSettle();

      await tap(tester, 'price.type.7');
      for (var i = 0; i < 4; i++) {
        await tap(tester, 'key.back');
      }
      await tap(tester, 'key.6');
      expect(textOf(tester, 'price.sheet.value'), '6');
      await tap(tester, 'price.sheet.confirm');
      expect(await checkoutTotal(tester), '₪ 18.00');
      expect(textOf(tester, 'price.value.7'), '₪ 6.00');

      await tap(tester, 'price.restore.7');
      expect(await checkoutTotal(tester), '₪ 19.50');
      expect(find.byKey(const Key('price.restore.7')), findsNothing);

      await tap(tester, 'price.type.7');
      await tap(tester, 'price.nudge.-50');
      await tap(tester, 'price.sheet.confirm');
      expect(await checkoutTotal(tester), '₪ 18.00', reason: '3 × 6.00');

      await tap(tester, 'checkout.addDiscount');
      await tester.enterText(find.byKey(const Key('checkout.discount')), '1');
      await tester.pumpAndSettle();
      expect(await checkoutTotal(tester), '₪ 17.00');

      api.on('POST /sales', saleCreated(total: '17.00', paid: '17.00', discount: '1.00'));
      await tap(tester, 'checkout.confirm');
      expect(lastSaleBody(), {
        'items': [
          {'product_id': 7, 'quantity': '3', 'unit_price': '6.00'},
        ],
        'discount_amount': '1.00',
        'paid_amount': '17.00',
        'payment_method': 'palpay',
        'receiving_account_id': 9,
      });
    });
  });

  group('sale scanner (camera stays on, cart over it)', () {
    final bread = productJson(id: 8, name: 'خبز عربي', barcode: '6223000111111', price: '3.00', stock: '20');

    testWidgets('successive products go into the panel; quantities change and lines go without losing the cart', (tester) async {
      api.onSequence('GET /products/lookup', [lookup(milk), lookup(bread)]);
      await pumpApp(tester);

      await scan(tester, milkCode);
      await scan(tester, '6223000111111');
      expect(find.byKey(const Key('cart.line.7')), findsOneWidget);
      expect(find.byKey(const Key('cart.line.8')), findsOneWidget);
      expect(cameras.single.pauses, 0, reason: 'the camera never stopped between the two products');

      await tap(tester, 'cart.inc.8');
      expect(textOf(tester, 'cart.qty.8'), '2');
      await tap(tester, 'cart.dec.7'); // quantity 1: the stepper removes the line
      expect(find.byKey(const Key('cart.line.7')), findsNothing);
      expect(find.byKey(const Key('cart.line.8')), findsOneWidget);
      expect(textOf(tester, 'cart.total'), '₪ 6.00');

      // Closing the camera keeps the cart for the sale tab.
      await tap(tester, 'saleScan.close');
      expect(scannerOpen(), isFalse);
      expect(textOf(tester, 'cart.total'), '₪ 6.00');
    });

    testWidgets('«علّق» beside «إتمام البيع» holds the cart; the camera stays open for the next one', (tester) async {
      api.onSequence('GET /products/lookup', [lookup(milk), lookup(bread)]);
      await pumpApp(tester);
      await scan(tester, milkCode);
      expect(find.byKey(const Key('scanner.hold')), findsOneWidget);

      await tap(tester, 'scanner.hold');
      expect(scannerOpen(), isTrue, reason: 'holding never leaves the camera');
      expect(find.byKey(const Key('cart.line.7')), findsNothing);
      expect(find.text('عُلّقت فاتورة زبون 1'), findsOneWidget);

      await scan(tester, '6223000111111');
      expect(find.byKey(const Key('cart.line.8')), findsOneWidget);
      expect(cameras.single.pauses, 0, reason: 'the camera kept reading');

      // Back on the sale tab the held cart waits in the grid under its number.
      await tap(tester, 'saleScan.close');
      expect(find.text('زبون 1'), findsOneWidget);
    });

    testWidgets('an owner\'s unknown barcode opens goods receiving with that code', (tester) async {
      api.on('GET /products/lookup', envelope(404, 'NOT_FOUND'));
      api.on('GET /products/catalog-lookup', const FakeResponse(200, {'data': {'product': null, 'catalog_product': null}}));
      api.on('GET /suppliers', const FakeResponse(200, {'data': <Object>[]}));
      await pumpApp(tester, role: 'owner');

      await scan(tester, '6290000000017');
      expect(find.byKey(const Key('unknownCode.flavour')), findsOneWidget, reason: 'a new product or a flavour of one');
      await tap(tester, 'unknownCode.new');
      expect(find.byType(GoodsItemScreen), findsOneWidget, reason: 'cartons, pieces and price, then the supplier');
      expect(
        find.descendant(of: find.byKey(const Key('goodsItem.scanned')), matching: find.text('6 290000 000017')),
        findsOneWidget,
      );
      expect(api.requestsTo('POST /products'), isEmpty, reason: 'no product is made without its delivery');

      // Left without saving: back on the camera, the code stays unknown and nothing was added.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(GoodsFlowScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(scannerOpen(), isTrue);
      expect(find.byKey(const Key('cart.feedback.unknown')), findsOneWidget);
    });

    testWidgets('an owner links an unknown flavour to a product, and it goes into the cart as that product', (tester) async {
      final pringles = productJson(id: 9, name: 'برنجلز 165غ', barcode: '5053990101573', price: '9.00', stock: '30');
      api.on('GET /products/lookup', envelope(404, 'NOT_FOUND'));
      api.on('GET /products', FakeResponse(200, {'data': [pringles]}));
      api.on('POST /products/9/barcodes', FakeResponse(201, {
        'message': 'ok',
        'product': {...pringles, 'barcodes': ['5053990101597']},
      }));
      await pumpApp(tester, role: 'owner');

      await scan(tester, '5053990101597');
      await tap(tester, 'unknownCode.flavour');
      expect(find.text('هذا الباركود طعم من أي صنف؟'), findsOneWidget);
      await tap(tester, 'productSearch.row.9');

      expect(api.requestsTo('POST /products/9/barcodes').single.data, {'barcode': '5053990101597'});
      expect(find.byKey(const Key('cart.line.9')), findsOneWidget, reason: 'sold as the product, at its price');
      expect(textOf(tester, 'cart.total'), '₪ 9.00');
      expect(api.requestsTo('POST /purchases'), isEmpty, reason: 'no goods receiving for a flavour');
    });

    testWidgets('a code another product has is refused with that product named; nothing is added', (tester) async {
      final pringles = productJson(id: 9, name: 'برنجلز 165غ', barcode: '5053990101573');
      api.on('GET /products/lookup', envelope(404, 'NOT_FOUND'));
      api.on('GET /products', FakeResponse(200, {'data': [pringles]}));
      api.on('POST /products/9/barcodes', envelope(422, 'VALIDATION_FAILED', errors: {'barcode': ['الباركود مستخدم للصنف «كولا» في متجرك.']}));
      await pumpApp(tester, role: 'owner');

      await scan(tester, '6251234567890');
      await tap(tester, 'unknownCode.flavour');
      await tap(tester, 'productSearch.row.9');

      expect(find.text('الباركود مستخدم للصنف «كولا» في متجرك.'), findsOneWidget);
      expect(find.byKey(const Key('cart.line.9')), findsNothing);
      expect(find.byKey(const Key('cart.feedback.unknown')), findsOneWidget);
    });

    testWidgets('«إتمام البيع» only opens payment; the camera holds until «بيع جديد», then reads again', (tester) async {
      api.on('GET /products/lookup', lookup(milk));
      await pumpApp(tester);
      await scan(tester, milkCode);

      await tap(tester, 'cart.checkout');
      expect(find.byType(CheckoutScreen), findsOneWidget);
      expect(api.requestsTo('POST /sales'), isEmpty, reason: 'opening payment never creates the sale');
      expect(cameras.single.pauses, 1);

      // Frames under the payment screen and the receipt are not read.
      cameras.single.read('6223000111111');
      await tester.pumpAndSettle();
      api.on('POST /sales', saleCreated(total: '6.50', paid: '6.50'));
      await tap(tester, 'checkout.confirm');
      expect(find.byType(ReceiptScreen), findsOneWidget);
      cameras.single.read('6223000111111');
      await tester.pumpAndSettle();
      expect(api.requestsTo('GET /products/lookup'), hasLength(1));
      expect(cameras.single.resumes, 0);

      await tap(tester, 'receipt.newSale');
      expect(scannerOpen(), isTrue, reason: 'back on the camera, ready for the next customer');
      expect(find.text('امسح أول صنف لتبدأ'), findsOneWidget);
      expect(cameras.single.resumes, 1);
      await scan(tester, milkCode);
      expect(find.byKey(const Key('cart.line.7')), findsOneWidget);
    });

    testWidgets('double taps open one payment screen and send one sale', (tester) async {
      api.on('GET /products/lookup', lookup(milk));
      await pumpApp(tester);
      await scan(tester, milkCode);

      await tester.tap(find.byKey(const Key('cart.checkout')));
      await tester.tap(find.byKey(const Key('cart.checkout')), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(CheckoutScreen, skipOffstage: false), findsOneWidget);

      api.on('POST /sales', saleCreated(total: '6.50', paid: '6.50'));
      await tester.ensureVisible(find.byKey(const Key('checkout.confirm')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('checkout.confirm')));
      await tester.tap(find.byKey(const Key('checkout.confirm')), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(api.requestsTo('POST /sales'), hasLength(1));
      expect(find.byType(ReceiptScreen), findsOneWidget);
    });

    testWidgets('a carton line next to the pieces: its own price, its pieces, sent as sale_unit pack', (tester) async {
      final water = {
        ...productJson(id: 12, name: 'ماء 600 مل', barcode: '6223000777777', price: '2.50', stock: '100'),
        'pack_size': 24,
        'pack_price': '54.00',
      };
      api.on('GET /products/lookup', lookup(water));
      await pumpApp(tester);
      await scan(tester, '6223000777777');

      await tap(tester, 'cart.more.12');
      await tap(tester, 'cart.addPack.12');
      await tap(tester, 'cart.inc.12.pack');
      await tap(tester, 'cart.more.12.pack');
      expect(find.byKey(const Key('cart.line.12.pack')), findsOneWidget);
      expect(textOf(tester, 'cart.qty.12.pack'), '2');
      expect(find.text('= 48 قطعة'), findsOneWidget);
      // The carton line's price is the carton's, under «سعر الكرتونة».
      expect(textOf(tester, 'price.value.12.pack'), '₪ 54.00');
      expect(find.text('سعر الكرتونة'), findsOneWidget);
      // 1 × 2.50 + 2 × 54.00
      expect(textOf(tester, 'cart.total'), '₪ 110.50');

      await tap(tester, 'cart.checkout');
      api.on('POST /sales', const FakeResponse(201, {
        'message': 'تم حفظ عملية البيع بنجاح.',
        'data': {
          'id': 9002, 'status': 'active', 'total_amount': '110.50', 'paid_amount': '110.50', 'debt_amount': '0.00', 'payment_method': 'cash',
          'items': [
            {'item_name': 'ماء 600 مل', 'unit': 'piece', 'sale_unit': 'piece', 'pack_size': null, 'quantity': '1', 'unit_price': '2.50', 'line_total': '2.50'},
            {'item_name': 'ماء 600 مل', 'unit': 'piece', 'sale_unit': 'pack', 'pack_size': 24, 'quantity': '2', 'base_quantity': '48', 'unit_price': '54.00', 'line_total': '108.00'},
          ],
          'customer': null, 'seller': {'id': 1, 'name': 'Demo owner'}, 'created_at': '2026-10-26T08:14:03.000000Z',
        },
        'flags': [],
        'warnings': [],
      }));
      await tap(tester, 'checkout.confirm');

      expect(lastSaleBody()['items'], [
        {'product_id': 12, 'quantity': '1'},
        {'product_id': 12, 'quantity': '2', 'sale_unit': 'pack'},
      ]);
      expect(find.byType(ReceiptScreen), findsOneWidget);
      expect(find.text('2 كرتونة'), findsOneWidget);
      expect(find.text('54.00'), findsOneWidget);
      expect(find.text('108.00'), findsOneWidget);
      expect(find.text('= 48 قطعة'), findsOneWidget);
    });

    testWidgets('an electronic method has its icon and is recorded only, never shown as verified', (tester) async {
      api.on('GET /products/lookup', lookup(milk));
      await pumpApp(tester);
      await scan(tester, milkCode);
      await tap(tester, 'cart.checkout');

      expect(find.byKey(const Key('checkout.methodNote')), findsNothing, reason: 'cash needs no note');
      for (final method in ['cash', 'jawwal_pay', 'palpay', 'bank_of_palestine']) {
        await tester.scrollUntilVisible(
          find.byKey(Key('checkout.method.$method')),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.byKey(Key('checkout.method.$method')), findsOneWidget);
      }
      await tap(tester, 'checkout.method.jawwal_pay');
      expect(find.textContaining('حسبة تسجّل الدفع فقط ولا تتحقق منه'), findsOneWidget);

      api.on('POST /sales', saleCreated(total: '6.50', paid: '6.50'));
      await tap(tester, 'checkout.confirm');
      expect(lastSaleBody()['payment_method'], 'jawwal_pay');
      expect(lastSaleBody()['paid_amount'], '6.50');
    });
  });

  group('M-06 receipt', () {
    testWidgets('owner voids with a required reason; the receipt shows «ملغاة»', (tester) async {
      api.on('GET /products/lookup', lookup(milk));
      await pumpApp(tester, role: 'owner');
      await scan(tester, milkCode);
      await tap(tester, 'cart.checkout');
      api.on('POST /sales', saleCreated(flags: ['NEGATIVE_STOCK']));
      await tap(tester, 'checkout.confirm');
      await tester.scrollUntilVisible(find.textContaining('بمخزون سالب'), 200, scrollable: find.byType(Scrollable).first);
      expect(find.textContaining('بمخزون سالب'), findsOneWidget);

      await tap(tester, 'receipt.void');
      await tap(tester, 'void.confirm');
      expect(find.text('اكتب سبب الإلغاء — يُحفظ في سجل التدقيق'), findsOneWidget);
      expect(api.requestsTo('POST /sales/9001/void'), isEmpty);

      api.on('POST /sales/9001/void', envelope(409, 'INVOICE_HAS_PAYMENTS'));
      await tester.enterText(find.byKey(const Key('void.reason')), 'خطأ في الإدخال');
      await tap(tester, 'void.confirm');
      expect(find.byKey(const Key('void.problem')), findsOneWidget);

      api.on('POST /sales/9001/void', saleCreated(status: 'voided'));
      await tap(tester, 'void.confirm');
      expect(jsonDecode(jsonEncode(api.requestsTo('POST /sales/9001/void').last.data)), {'reason': 'خطأ في الإدخال'});
      await tester.scrollUntilVisible(find.text('أُلغيت الفاتورة'), -200, scrollable: find.byType(Scrollable).first);
      expect(find.text('أُلغيت الفاتورة'), findsOneWidget);
      expect(find.text('ملغاة'), findsOneWidget);
      expect(find.byKey(const Key('receipt.void')), findsNothing);
    });
  });
  // 2026-12-20: a clothing shop's stock comes with factory barcodes. An unknown one at the till is
  // a new model (received in its sizes, the code on one of them) or a size of a model it has.
  group('clothing shop: factory barcodes', () {
    const factoryCode = '8691234567890';

    Map<String, dynamic> size(int id, String name, String size, {int group = 10, String? color = 'أزرق', String stock = '3', String price = '120.00'}) => {
      ...productJson(id: id, name: [name, size, ?color].join(' '), barcode: '20${id.toString().padLeft(10, '0')}0', price: price, stock: stock),
      'size': size,
      'color': color,
      'group_id': group,
    };

    Finder listOf(Type screen) => find.descendant(of: find.byType(screen), matching: find.byType(Scrollable)).first;

    testWidgets('an owner links an unknown code to a size of a model, even a sold-out one', (tester) async {
      final rows = [size(10, 'بنطلون جينز', '30'), size(11, 'بنطلون جينز', '32', stock: '0')];
      api.on('GET /products/lookup', envelope(404, 'NOT_FOUND'));
      api.on('GET /products', FakeResponse(200, {'data': rows}));
      api.on('GET /products/10/variants', FakeResponse(200, {'data': rows}));
      api.on('POST /products/11/barcodes', FakeResponse(201, {
        'message': 'ok',
        'product': {...rows[1], 'barcodes': [factoryCode]},
      }));
      await pumpApp(tester, role: 'owner', businessType: 'clothing');

      await scan(tester, factoryCode);
      expect(find.text('موديل جديد'), findsOneWidget, reason: 'the clothing trade’s words, not a flavour');
      expect(find.text('مقاس من موديل موجود'), findsOneWidget);
      expect(find.text('طعم أو شكل تاني لصنف موجود'), findsNothing);

      await tap(tester, 'unknownCode.flavour');
      expect(find.text('هالباركود لأي موديل؟'), findsOneWidget);
      await tap(tester, 'productSearch.model.10');
      expect(find.text('اختار مقاس ولون هالباركود'), findsOneWidget);
      await tap(tester, 'sizeGrid.11');

      expect(api.requestsTo('POST /products/11/barcodes').single.data, {'barcode': factoryCode});
      expect(api.requestsTo('POST /purchases'), isEmpty);
    });

    testWidgets('a new model from the till: the code waits for its size, then goes on it alone', (tester) async {
      final root = size(20, 'قميص كتان', 'S', group: 20, color: null, stock: '0', price: '90.00');
      final rows = [root, size(21, 'قميص كتان', 'M', group: 20, color: null, stock: '0', price: '90.00')];
      api.on('GET /products/lookup', envelope(404, 'NOT_FOUND'));
      api.on('GET /suppliers', const FakeResponse(200, {'data': []}));
      api.on('GET /clothing/labels', const FakeResponse(200, {'data': {'categories': [], 'seasons': []}}));
      api.on('POST /products', FakeResponse(201, {'message': 'ok', 'data': {...root, 'size': null}}));
      api.on('POST /products/20/variants', FakeResponse(200, {'data': rows}));
      api.on('POST /products/21/barcodes', FakeResponse(201, {
        'message': 'ok',
        'product': {...rows[1], 'barcodes': [factoryCode]},
      }));
      await pumpApp(tester, role: 'owner', businessType: 'clothing');

      await scan(tester, factoryCode);
      await tap(tester, 'unknownCode.new');
      expect(find.byType(ReceiveModelScreen), findsOneWidget, reason: 'a model in its sizes, not a single item');

      await tester.enterText(find.byKey(const Key('clothingReceive.name')), 'قميص كتان');
      await tester.enterText(find.byKey(const Key('clothingReceive.price')), '90');
      for (final label in ['S', 'M']) {
        final chip = find.widgetWithText(FilterChip, label);
        await tester.scrollUntilVisible(chip, 200, scrollable: listOf(ReceiveModelScreen));
        await tester.tap(chip);
        await tester.pumpAndSettle();
      }
      for (final (label, n) in [('S', '2'), ('M', '3')]) {
        final field = find.byKey(Key('clothingReceive.qty.$label.'));
        await tester.scrollUntilVisible(field, 200, scrollable: listOf(ReceiveModelScreen));
        await tester.enterText(field, n);
        await tester.pumpAndSettle();
      }
      await tester.scrollUntilVisible(find.byKey(const Key('clothingReceive.pending')), 200, scrollable: listOf(ReceiveModelScreen));

      // Two sizes came in: the app does not guess which one the code is on.
      await tap(tester, 'clothingReceive.save');
      expect(api.requestsTo('POST /products'), isEmpty, reason: 'nothing is made until the code has its size');
      expect(find.byKey(const Key('clothingReceive.pending')), findsOneWidget);

      await tap(tester, 'clothingReceive.assign.M.');
      expect(find.byKey(const Key('clothingReceive.pending')), findsNothing);
      await tap(tester, 'clothingReceive.save');

      expect(api.requestsTo('POST /products/21/barcodes').single.data, {'barcode': factoryCode});
      expect(api.requestsTo('POST /products/20/barcodes'), isEmpty);
      expect(find.byType(GoodsFlowScreen), findsOneWidget);
      expect(find.byKey(const Key('goods.line.0')), findsOneWidget);
      expect(find.byKey(const Key('goods.line.1')), findsOneWidget);
    });

    testWidgets('a factory barcode another item has is refused with its name when scanned on receiving', (tester) async {
      final socks = productJson(id: 5, name: 'جرابات قطن', barcode: '8690000000005');
      api.on('GET /products/lookup', FakeResponse(200, {'data': socks}));
      api.on('GET /suppliers', const FakeResponse(200, {'data': []}));
      api.on('GET /clothing/labels', const FakeResponse(200, {'data': {'categories': [], 'seasons': []}}));
      api.on('GET /products', const FakeResponse(200, {'data': []}));
      await pumpApp(tester, role: 'owner', businessType: 'clothing');
      await tap(tester, 'nav.products');
      await tap(tester, 'products.add');
      await tap(tester, 'goods.clothingModel');
      expect(find.byType(ReceiveModelScreen), findsOneWidget);

      await tester.enterText(find.byKey(const Key('clothingReceive.name')), 'قميص');
      final field = find.byKey(const Key('clothingReceive.qty..'));
      await tester.scrollUntilVisible(field, 200, scrollable: listOf(ReceiveModelScreen));
      await tester.enterText(field, '4');
      await tester.pumpAndSettle();
      final scanButton = find.byKey(const Key('clothingReceive.scan..'));
      await tester.scrollUntilVisible(scanButton, 200, scrollable: listOf(ReceiveModelScreen));
      await tester.tap(scanButton);
      await tester.pumpAndSettle();
      cameras.last.read('8690000000005');
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('هالباركود لـ «جرابات قطن» بالمحل'), -200, scrollable: listOf(ReceiveModelScreen));
      expect(find.text('هالباركود لـ «جرابات قطن» بالمحل'), findsOneWidget);
      await tester.scrollUntilVisible(scanButton, 200, scrollable: listOf(ReceiveModelScreen));
      expect(scanButton, findsOneWidget, reason: 'the size still has no barcode');
    });
  });
}
