import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/core/offline/offline_store.dart';
import 'package:smartshop/features/products/domain/product.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'offline_test.dart' show memoryStore;
import 'products_test.dart' show productJson;

/// Flavours: every flavour's barcode of an item rings up as the one product, offline too.
void main() {
  sqfliteFfiInit();

  test('a product carries its extra barcodes and keeps them through the held-cart shape', () {
    final product = Product.fromJson({...productJson(id: 9), 'barcodes': ['5053990101597', '5053990101580']});
    expect(product.barcodes, ['5053990101597', '5053990101580']);
    expect(Product.fromJson(product.toJson()).barcodes, product.barcodes);
    expect(Product.fromJson(productJson(id: 9)).barcodes, isEmpty, reason: 'older answers have no list');
  });

  group('the phone catalog', () {
    late OfflineStore store;

    setUp(() => store = memoryStore());
    tearDown(() => store.close());

    test('finds the product by any flavour, and a refreshed list replaces the old one', () async {
      await store.upsertProducts([
        {...productJson(id: 9, name: 'برنجلز', barcode: '5053990101573'), 'barcodes': ['5053990101597', '5053990101580']},
        productJson(id: 10, name: 'كولا', barcode: '6251234567890'),
      ]);

      expect((await store.productByBarcode('5053990101597'))!.id, 9);
      expect((await store.productByBarcode('5053990101573'))!.id, 9, reason: 'its own barcode still works');
      expect([for (final p in await store.searchProducts('5053990101580')) p.id], [9]);

      // A flavour removed on the server stops ringing it up after the next sync.
      await store.upsertProducts([{...productJson(id: 9, name: 'برنجلز', barcode: '5053990101573'), 'barcodes': ['5053990101580']}]);
      expect(await store.productByBarcode('5053990101597'), isNull);
      expect((await store.productByBarcode('5053990101580'))!.id, 9);

      // A product row without the list (another feed) leaves the flavours as they are.
      await store.upsertProducts([productJson(id: 9, name: 'برنجلز', barcode: '5053990101573')]);
      expect((await store.productByBarcode('5053990101580'))!.id, 9);

      await store.clearCatalog();
      expect(await store.productByBarcode('5053990101580'), isNull);
    });

    test('a phone with the older catalog gets the table and fetches every product again', () async {
      final file = '${await databaseFactoryFfiNoIsolate.getDatabasesPath()}/extra_barcodes_upgrade_test.db';
      await databaseFactoryFfiNoIsolate.deleteDatabase(file);
      final old = await databaseFactoryFfiNoIsolate.openDatabase(
        file,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            await db.execute(
              'CREATE TABLE products (id INTEGER PRIMARY KEY, search_key TEXT NOT NULL, barcode TEXT, '
              'status TEXT NOT NULL, stock_milli INTEGER NOT NULL, json TEXT NOT NULL)',
            );
            await db.execute('CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT)');
            await db.execute('CREATE TABLE outbox (seq INTEGER PRIMARY KEY AUTOINCREMENT, overlay INTEGER NOT NULL DEFAULT 1)');
            await db.execute('CREATE TABLE effects (seq INTEGER NOT NULL, kind TEXT NOT NULL, ref_id INTEGER NOT NULL, delta INTEGER NOT NULL)');
            await db.insert('meta', {'key': 'since.products', 'value': '2026-12-01T00:00:00+00:00'});
            await db.insert('meta', {'key': 'since.customers', 'value': '2026-12-01T00:00:00+00:00'});
          },
        ),
      );
      await old.close();

      final upgraded = OfflineStore(databaseFactoryFfiNoIsolate, path: file);
      expect(await upgraded.meta('since.products'), isNull, reason: 'the next sync brings the flavours of every product');
      expect(await upgraded.meta('since.customers'), isNotNull);
      await upgraded.upsertProducts([{...productJson(id: 9), 'barcodes': ['5053990101597']}]);
      expect((await upgraded.productByBarcode('5053990101597'))!.id, 9);
      await upgraded.close();
      await databaseFactoryFfiNoIsolate.deleteDatabase(file);
    });
  });
}
