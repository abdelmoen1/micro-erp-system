import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';
import 'package:smartshop/features/products/domain/product.dart';
import 'package:smartshop/features/sale/application/held_carts.dart';
import 'package:smartshop/features/sale/domain/cart.dart';
import 'package:smartshop/features/sale/presentation/checkout_screen.dart';
import 'package:smartshop/features/sale/presentation/receipt_screen.dart';

import '../support/fake_api.dart';
import 'products_test.dart' show productJson;
import 'sale_flow_test.dart' show saleCreated;

/// 2026-11-28: held carts as a grid that opens payment, each with its own number; a transfer sale
/// is final at once (no suspended invoice) and needs the store's account it went to.
void main() {
  late FakeApi api;

  Map<String, dynamic> account(int id, String name) => {
    'id': id,
    'provider': 'palpay',
    'account_name': name,
    'account_identifier': '05990000$id',
    'active': true,
  };

  String heldJson() {
    Cart cart(int id) => Cart.empty.addPiece(
      Product.fromJson(productJson(id: id, name: 'P$id', barcode: '$id$id$id', price: '5.00', stock: '9')),
    );
    return jsonEncode([
      HeldCart(id: 'a', number: 1, label: '', heldAt: DateTime(2026, 11, 28, 9), cart: cart(1)).toJson(),
      HeldCart(id: 'b', number: 2, label: '', heldAt: DateTime(2026, 11, 28, 9, 5), cart: cart(2)).toJson(),
      HeldCart(id: 'c', number: 3, label: 'أبو أحمد', heldAt: DateTime(2026, 11, 28, 9, 10), cart: cart(3)).toJson(),
    ]);
  }

  Future<void> pumpTill(WidgetTester tester) async {
    api.on('GET /me', meOk(role: 'employee'));
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          keyValueStoreProvider.overrideWithValue(
            MemoryKeyValueStore({AuthRepository.tokenKey: '1|tok', 'held_carts.store.1': heldJson()}),
          ),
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

  setUp(() {
    api = FakeApi();
    api.on('GET /dashboard', dashboardOk());
  });

  testWidgets('held carts show as a grid; cart 1 opens payment with its own products', (tester) async {
    api.on(
      'GET /receiving-accounts',
      FakeResponse(200, {
        'data': [account(9, 'حساب المحل')],
      }),
    );
    await pumpTill(tester);

    expect(find.byKey(const Key('cart.held')), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('زبون 1'), findsOneWidget);
    expect(find.text('زبون 2'), findsOneWidget);
    expect(find.text('أبو أحمد'), findsOneWidget);

    await tap(tester, find.byKey(const Key('cart.held.a')));
    expect(find.byType(CheckoutScreen), findsOneWidget, reason: 'a held cart goes straight to payment');

    // Back at the till: cart 1's product is on it, and the other two keep their numbers.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cart.line.1')), findsOneWidget);
    expect(find.byKey(const Key('cart.line.2')), findsNothing);
    expect(find.text('زبون 2'), findsOneWidget);
    expect(find.text('زبون 1'), findsNothing);
  });

  testWidgets('a transfer cannot be completed without its account, then is final at once', (tester) async {
    api.on(
      'GET /receiving-accounts',
      FakeResponse(200, {
        'data': [account(9, 'حساب المحل'), account(10, 'حساب البيت')],
      }),
    );
    api.on('POST /sales', saleCreated(total: '5.00', paid: '5.00'));
    await pumpTill(tester);
    await tap(tester, find.byKey(const Key('cart.held.a')));

    // Two PalPay accounts: nothing is chosen for the cashier, and there is no «suspend» button.
    expect(find.text('تعليق بانتظار التحويل'), findsNothing);
    // «تأكيد» without it: nothing is sent and the account picker opens at once.
    await tap(tester, find.byKey(const Key('checkout.confirm')));
    expect(api.requestsTo('POST /sales'), isEmpty);
    expect(api.requestsTo('POST /suspended-invoices'), isEmpty);
    expect(find.text('حساب البيت'), findsOneWidget);
    await tap(tester, find.text('حساب البيت'));
    await tester.scrollUntilVisible(
      find.byKey(const Key('checkout.pickAccount')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('checkout.accountMissing')), findsNothing);

    await tap(tester, find.byKey(const Key('checkout.confirm')));
    final body = api.requestsTo('POST /sales').single.data as Map<String, dynamic>;
    expect(body['payment_method'], 'palpay');
    expect(body['receiving_account_id'], 10);
    expect(find.byType(ReceiptScreen), findsOneWidget);
  });

  testWidgets('cash needs no account and sends none', (tester) async {
    api.on(
      'GET /receiving-accounts',
      FakeResponse(200, {
        'data': [account(9, 'حساب المحل')],
      }),
    );
    api.on('POST /sales', saleCreated(total: '5.00', paid: '5.00'));
    await pumpTill(tester);
    await tap(tester, find.byKey(const Key('cart.held.a')));

    await tap(tester, find.byKey(const Key('checkout.method.cash')));
    expect(find.byKey(const Key('checkout.pickAccount'), skipOffstage: false), findsNothing);
    await tap(tester, find.byKey(const Key('checkout.confirm')));
    final body = api.requestsTo('POST /sales').single.data as Map<String, dynamic>;
    expect(body['payment_method'], 'cash');
    expect(body.containsKey('receiving_account_id'), isFalse);
  });

  testWidgets('More no longer lists suspended invoices', (tester) async {
    await pumpTill(tester);
    await tap(tester, find.byKey(const Key('nav.more')));
    expect(find.byKey(const Key('more.suspendedInvoices')), findsNothing);
    expect(find.text('الفواتير المعلقة'), findsNothing);
  });
}
