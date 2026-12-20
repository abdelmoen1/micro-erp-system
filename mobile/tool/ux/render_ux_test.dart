// Renders the app's screens to PNG for UX before/after review, from the real widgets against
// the faked API the tests use. Run from mobile/:
//
//   flutter test --no-pub tool/ux/render_ux_test.dart --dart-define=UX_DIR=<dir>
//
// Writes <dir>/<name>.png at 1080×2280 (a common 6.5" phone).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/app.dart';
import 'package:smartshop/core/money/fixed_point.dart';
import 'package:smartshop/core/providers.dart';
import 'package:smartshop/core/storage/key_value_store.dart';
import 'package:smartshop/features/auth/data/auth_repository.dart';
import 'package:smartshop/features/guide/coach_tour.dart';
import 'package:smartshop/features/home/dashboard.dart';
import 'package:smartshop/features/products/domain/product.dart';
import 'package:smartshop/features/sale/application/cart_controller.dart';

import '../../test/support/fake_api.dart';

const _dir = String.fromEnvironment('UX_DIR');

Future<void> _loadFonts() async {
  for (final family in ['IBMPlexSansArabic', 'FlutterTest']) {
    final loader = FontLoader(family);
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-$w.ttf'));
    }
    await loader.load();
  }
  final flutterRoot = Platform.environment['FLUTTER_ROOT']!;
  final icons = File('$flutterRoot/bin/cache/artifacts/material_fonts/materialicons-regular.otf').readAsBytesSync();
  await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons)))).load();
}

Map<String, dynamic> _product(int id, String name, String barcode, String price, String stock, {int? pack, String? packPrice}) => {
  'id': id,
  'name': name,
  'barcode': barcode,
  'unit': 'piece',
  'selling_price': price,
  'cost_price': null,
  'current_stock': stock,
  'minimum_stock': '5',
  'is_low_stock': false,
  'status': 'active',
  'pack_size': pack,
  'pack_price': packPrice,
};

void main() {
  testWidgets('render UX screens', (tester) async {
    final api = FakeApi()..on('GET /me', meOk(role: 'owner'));
    final disk = MemoryKeyValueStore();
    await disk.write(AuthRepository.tokenKey, 'tok');
    // A shop past its first day: the welcome guide card is already dismissed.
    await disk.write(guideSeenKey(1), '1');

    await tester.runAsync(_loadFonts);
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 72, bottom: 72);
    addTearDown(tester.view.reset);

    const boundary = Key('shot');
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: ProviderScope(
          retry: (_, _) => null,
          overrides: [keyValueStoreProvider.overrideWithValue(disk), httpAdapterProvider.overrideWithValue(api)],
          child: const SmartShopApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // [settle] false for screens with a looping animation (the guide's pulse never settles).
    Future<void> shot(String name, {bool settle = true}) async {
      // The fake API answers only what a test sets up; the shots show a shop that is online.
      ProviderScope.containerOf(tester.element(find.byType(SmartShopApp))).read(serverReachableProvider.notifier).report(true);
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        await tester.pump(const Duration(milliseconds: 900));
      }
      await tester.runAsync(() async {
        final image = await tester.renderObject<RenderRepaintBoundary>(find.byKey(boundary)).toImage(pixelRatio: 3);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$_dir/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    final container = ProviderScope.containerOf(tester.element(find.byType(SmartShopApp)));
    final basket = [
      (_product(1, 'اندومي نكهة دجاج خاصة', '0089686120196', '2.00', '57', pack: 30, packPrice: '60.00'), 5),
      (_product(2, 'البقرة الضاحكة', '3073781205114', '5.00', '40', pack: 40, packPrice: '240.00'), 2),
      (_product(3, 'برنجز بصل', '5053990101580', '10.00', '38'), 3),
      (_product(4, 'اريال 4.5 كيلو', '8001090621689', '60.00', '12'), 1),
      (_product(5, 'حليب طويل الأجل 1 لتر', '6223000456789', '6.50', '40'), 2),
    ];
    final cart = container.read(cartControllerProvider.notifier);
    for (final (json, n) in basket) {
      cart.setQuantity(Product.fromJson(json), Quantity.whole(n));
    }

    // The other tabs: a small sample shop.
    api
      ..on(
        'GET /dashboard',
        const FakeResponse(200, {
          'data': {
            'summary': {'total_sales': '204.00', 'net_sales': '203.50', 'invoices_count': 6},
            'sales': {'total': '204.00', 'cash': '204.00', 'credit': '0.00'},
            'payments': {'today': '0.00'},
            'collections': {'at_sale': '204.00', 'debt_repayments': '0.00', 'total': '204.00', 'refunded': '0.50', 'net': '203.50'},
            'returns': {'count': 1, 'total': '0.50', 'refunded': '0.50'},
            'purchases': {'count': 0, 'total': '0.00'},
            'debts': {'total_remaining': '394.50'},
            'customers': {'with_outstanding_debts': 6},
            'insights': {
              'low_stock': {'count': 3},
              'overdue': {'count': 1, 'amount': '217.00'},
            },
            'recent_invoices': <Object>[],
          },
        }),
      )
      ..on(
        'GET /customers',
        const FakeResponse(200, {
          'data': [
            {'id': 1, 'name': 'نادر الحلو', 'phone': '0599012390', 'status': 'active', 'balance': '37.00', 'overdue': '0.00'},
            {'id': 2, 'name': 'إياد مهنا', 'phone': '0593901289', 'status': 'active', 'balance': '22.00', 'overdue': '0.00'},
            {'id': 3, 'name': 'أم خليل السقا', 'phone': '0594890178', 'status': 'active', 'balance': '0.00', 'overdue': '0.00'},
            {'id': 4, 'name': 'رامي شعث', 'phone': '0567789067', 'status': 'active', 'balance': '0.00', 'overdue': '0.00'},
            {'id': 5, 'name': 'أبو يوسف عياد', 'phone': '0595678956', 'status': 'active', 'balance': '217.00', 'overdue': '217.00'},
            {'id': 6, 'name': 'خالد الريس', 'phone': '0592567845', 'status': 'active', 'balance': '10.00', 'overdue': '0.00'},
            {'id': 7, 'name': 'سماح أبو شمالة', 'phone': '0598811223', 'status': 'active', 'balance': '108.50', 'overdue': '0.00'},
          ],
        }),
      )
      ..on(
        'GET /products',
        FakeResponse(200, {
          'data': [for (final (json, _) in basket) json],
          'links': <String, dynamic>{},
          'meta': {'current_page': 1, 'per_page': 50, 'total': basket.length},
        }),
      )
      ..on(
        'GET /products/stock-value',
        const FakeResponse(200, {
          'data': {'cost_value': '59175.19', 'selling_value': '72812.50', 'products_count': 214, 'missing_cost_count': 0},
        }),
      );

    Future<void> tab(String name) async {
      container.invalidate(dashboardProvider);
      await tester.tap(find.byKey(Key('nav.$name')));
      await tester.pumpAndSettle();
      await shot(name);
    }

    await tab('home');
    // The guide over Home: its first two steps.
    container.read(guideTourProvider.notifier).start(GuideChapter.home);
    await tester.pump(const Duration(milliseconds: 900));
    await shot('tour-1', settle: false);
    final guideNext = find.byKey(const Key('guide.next'));
    if (guideNext.evaluate().isNotEmpty) {
      await tester.tap(guideNext);
      await tester.pump(const Duration(milliseconds: 900));
      await shot('tour-2', settle: false);
    }
    await container.read(guideTourProvider.notifier).finish();
    await tester.pumpAndSettle();
    await tab('customers');
    await tab('products');
    await tab('more');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -1200));
    await shot('more-2');

    // Inner screens.
    Map<String, dynamic> sale(int id, String total, String paid, String at) => {
      'id': id,
      'status': 'active',
      'total_amount': total,
      'paid_amount': paid,
      'debt_amount': (double.parse(total) - double.parse(paid)).toStringAsFixed(2),
      'payment_method': paid == '0.00' ? null : 'palpay',
      'created_at': at,
      'items': [
        {
          'id': id,
          'product_id': 3,
          'item_name': 'برنجز بصل',
          'unit': 'piece',
          'quantity': '3',
          'returned_quantity': '0',
          'unit_price': '10.00',
          'line_total': '30.00',
        },
      ],
      'customer': {'id': 5, 'name': 'أبو يوسف عياد'},
      'seller': {'id': 1, 'name': 'أبو أحمد'},
      'returns': <Object>[],
      'returned_amount': '0.00',
    };
    api
      ..on(
        'GET /customers/5/summary',
        const FakeResponse(200, {
          'data': {'remaining': '217.00', 'overdue': '217.00', 'open_debts_count': 2, 'credit_limit': '500.00'},
        }),
      )
      ..on(
        'GET /debts',
        const FakeResponse(200, {
          'data': [
            {'id': 1, 'invoice_id': 12, 'source': 'sale', 'remaining_amount': '130.50', 'due_date': '2026-12-01'},
            {'id': 2, 'invoice_id': 37, 'source': 'sale', 'remaining_amount': '86.50', 'due_date': null},
          ],
        }),
      )
      ..on('GET /payments', const FakeResponse(200, {'data': <Object>[]}))
      ..on(
        'GET /receiving-accounts',
        const FakeResponse(200, {
          'data': [
            {'id': 9, 'provider': 'palpay', 'account_name': 'حساب المحل', 'account_identifier': '0599000000', 'active': true},
          ],
        }),
      )
      ..on('GET /products/3', FakeResponse(200, {'data': basket[2].$1}))
      ..on(
        'GET /products/3/movements',
        const FakeResponse(200, {
          'data': [
            {
              'id': 3,
              'type': 'sale',
              'quantity': '-3',
              'balance_after': '38',
              'reason': null,
              'reference_type': 'invoice',
              'reference_id': 40,
              'created_at': '2026-12-16T09:30:00Z',
            },
            {
              'id': 2,
              'type': 'purchase',
              'quantity': '24',
              'balance_after': '41',
              'reason': null,
              'reference_type': 'purchase',
              'reference_id': 7,
              'created_at': '2026-12-15T08:00:00Z',
            },
            {
              'id': 1,
              'type': 'opening',
              'quantity': '17',
              'balance_after': '17',
              'reason': null,
              'reference_type': null,
              'reference_id': null,
              'created_at': '2026-12-01T09:30:00Z',
            },
          ],
        }),
      )
      ..on(
        'GET /sales',
        FakeResponse(200, {
          'data': [
            sale(43, '30.00', '30.00', '2026-12-16T11:20:00Z'),
            sale(42, '45.50', '0.00', '2026-12-16T10:05:00Z'),
            sale(41, '12.00', '12.00', '2026-12-16T09:40:00Z'),
          ],
          'meta': {'current_page': 1, 'last_page': 1},
        }),
      );

    Future<void> back() async {
      // ignore: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    Future<void> inner(String name, Future<void> Function() open) async {
      try {
        await open();
        await shot(name);
      } on Object catch (e) {
        File('$_dir/errors.txt').writeAsStringSync('$name: $e\n', mode: FileMode.append);
      }
    }

    await tester.tap(find.byKey(const Key('nav.customers')));
    await tester.pumpAndSettle();
    await inner('customer', () async {
      await tester.tap(find.byKey(const Key('customers.row.5')));
      await tester.pumpAndSettle();
    });
    await inner('pay', () async {
      await tester.tap(find.byKey(const Key('customer.pay')));
      await tester.pumpAndSettle();
    });
    await back();
    await back();
    await tester.tap(find.byKey(const Key('nav.products')));
    await tester.pumpAndSettle();
    await inner('product', () async {
      await tester.tap(find.byKey(const Key('products.row.3')));
      await tester.pumpAndSettle();
    });
    await back();
    await tester.tap(find.byKey(const Key('nav.more')));
    await tester.pumpAndSettle();
    await inner('sales', () async {
      await tester.ensureVisible(find.byKey(const Key('more.sales')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('more.sales')));
      await tester.pumpAndSettle();
    });
    await back();
    api
      ..on(
        'GET /returns/sales',
        const FakeResponse(200, {
          'data': <Object>[],
          'meta': {'current_page': 1, 'last_page': 1},
        }),
      )
      ..on(
        'GET /users',
        const FakeResponse(200, {
          'data': [
            {'id': 5, 'name': 'سامي', 'phone': '0599111222', 'role': 'employee', 'status': 'active'},
            {'id': 6, 'name': 'رامي', 'phone': '0599333444', 'role': 'manager', 'status': 'inactive'},
          ],
        }),
      )
      ..on(
        'GET /suppliers',
        const FakeResponse(200, {
          'data': [
            {'id': 7, 'name': 'التاج مول', 'phone': '0599777888', 'balance': '640.00', 'purchases_count': 3},
          ],
        }),
      )
      ..on(
        'GET /purchases',
        const FakeResponse(200, {
          'data': [
            {
              'id': 12,
              'supplier': {'id': 7, 'name': 'التاج مول'},
              'total': '240.00',
              'returned_amount': '0.00',
              'lines_count': 1,
              'by': 'أبو أحمد',
              'at': '2026-12-15T08:00:00Z',
              'items': <Object>[],
              'returns': <Object>[],
            },
          ],
          'meta': {'current_page': 1, 'last_page': 1},
        }),
      )
      ..on('GET /sales/42', FakeResponse(200, {'data': sale(42, '45.50', '0.00', '2026-12-16T10:05:00Z')}))
      ..on(
        'GET /my-store',
        const FakeResponse(200, {
          'user': 'أبو أحمد',
          'store': {'id': 1, 'name': 'سوبرماركت الشاطئ', 'phone': '0599000001', 'address': 'غزة', 'area': null},
        }),
      );
    for (final page in ['staff', 'suppliers', 'purchases', 'store', 'count']) {
      await inner(page, () async {
        await tester.ensureVisible(find.byKey(Key('more.$page')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key('more.$page')));
        await tester.pumpAndSettle();
      });
      await back();
    }
    await inner('goods', () async {
      await tester.ensureVisible(find.byKey(const Key('more.purchases')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('more.purchases')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('purchases.add')));
      await tester.pumpAndSettle();
    });
    await back();
    await back();
    await inner('saleDetail', () async {
      await tester.ensureVisible(find.byKey(const Key('more.sales')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('more.sales')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sales.row.42')));
      await tester.pumpAndSettle();
    });
    await back();
    await back();
    await inner('returns', () async {
      await tester.ensureVisible(find.byKey(const Key('more.returns')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('more.returns')));
      await tester.pumpAndSettle();
    });
    await back();
    await tester.tap(find.byKey(const Key('nav.pos')));
    await tester.pumpAndSettle();
    await shot('pos');

    final more = find.byKey(const Key('cart.more.1'));
    if (more.evaluate().isNotEmpty) {
      await tester.tap(more);
      await shot('pos-open');
      await tester.tap(more);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('الدفع').last);
    await shot('checkout');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await shot('checkout-2');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
    await shot('checkout-3');
  });

  testWidgets('render sign-in screens', (tester) async {
    final api = FakeApi();
    await tester.runAsync(_loadFonts);
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 72, bottom: 72);
    addTearDown(tester.view.reset);
    const boundary = Key('shot');
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: ProviderScope(
          retry: (_, _) => null,
          overrides: [keyValueStoreProvider.overrideWithValue(MemoryKeyValueStore()), httpAdapterProvider.overrideWithValue(api)],
          child: const SmartShopApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final image = await tester.renderObject<RenderRepaintBoundary>(find.byKey(boundary)).toImage(pixelRatio: 3);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$_dir/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    for (var i = 1; i <= 4; i++) {
      await shot('welcome-$i');
      await tester.tap(find.byKey(const Key('welcome.next')));
      await tester.pumpAndSettle();
    }
    await shot('login');
    final register = find.byKey(const Key('login.register'));
    if (register.evaluate().isNotEmpty) {
      await tester.tap(register);
      await shot('register');
    }
  });
}
