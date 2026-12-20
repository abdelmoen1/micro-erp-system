import 'dart:convert';
import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';

import '../../features/customers/domain/customer.dart';
import '../../features/products/domain/product.dart';
import '../api/idempotency_key_store.dart';
import '../money/fixed_point.dart';

/// Where a queued item stands (doc 16 §3). `done` = applied, duplicate or flagged on the server;
/// `review` = held by the server (conflict / rejected), resolved by a manager on the web.
enum OutboxState { pending, done, review }

/// A sale or payment committed on the phone and waiting for, or past, the sync (US-1103).
class OutboxItem {
  const OutboxItem({
    required this.seq,
    required this.clientTransactionId,
    required this.userId,
    required this.type,
    required this.payload,
    required this.occurredAt,
    required this.state,
    required this.summary,
    this.charged = const [],
    this.attempts = 0,
    this.lastError,
    this.serverId,
    this.flags = const [],
  });

  factory OutboxItem._fromRow(Map<String, Object?> row) => OutboxItem(
    seq: row['seq']! as int,
    clientTransactionId: row['ctid']! as String,
    userId: row['user_id'] as int?,
    type: row['type']! as String,
    payload: jsonDecode(row['payload']! as String) as Map<String, dynamic>,
    charged: [for (final c in jsonDecode(row['charged'] as String? ?? '[]') as List<dynamic>) c as Map<String, dynamic>],
    occurredAt: DateTime.parse(row['occurred_at']! as String),
    state: OutboxState.values.byName(row['state']! as String),
    summary: jsonDecode(row['summary'] as String? ?? '{}') as Map<String, dynamic>,
    attempts: row['attempts'] as int? ?? 0,
    lastError: row['last_error'] as String?,
    serverId: row['server_id'] as String?,
    flags: [for (final f in jsonDecode(row['flags'] as String? ?? '[]') as List<dynamic>) f as String],
  );

  /// FIFO position (BR-05): SQLite's autoincrement, never reused.
  final int seq;

  /// The Idempotency-Key of this operation on the server.
  final String clientTransactionId;
  final int? userId;

  /// `sale`, `payment` or `purchase` (goods received from a supplier).
  final String type;

  /// The exact body of the online request (`POST /sales` or pay-all, plus `customer_id`).
  final Map<String, dynamic> payload;

  /// Sales only: the unit prices the cashier charged (doc 16 decision A).
  final List<Map<String, dynamic>> charged;

  /// BR-08: when it happened on the phone.
  final DateTime occurredAt;
  final OutboxState state;

  /// What the lists show without parsing the payload: `total`, `paid`, `debt`, `amount`,
  /// `customer_name`, `method`.
  final Map<String, dynamic> summary;
  final int attempts;

  /// `CODE: message` of the last failure (held reason, or the technical error).
  final String? lastError;
  final String? serverId;
  final List<String> flags;

  /// D-18: more than 10 technical failures: listed as stuck.
  bool get stuck => state == OutboxState.pending && attempts > 10;

  /// A short reference shown on an offline receipt until the server number exists.
  String get localRef => clientTransactionId.substring(0, 8).toUpperCase();

  Money get amount => Money.parse('${summary[type == 'payment' ? 'amount' : 'total'] ?? '0.00'}');

  /// A delivery: by line, the id the phone gave a new product (negative), or null for a product the
  /// server already knows. The server's answer turns them into real ids.
  List<int?> get localProductIds => [
    for (final id in summary['local_ids'] as List<dynamic>? ?? const []) (id as num?)?.toInt(),
  ];

  bool get bringsNewProducts => type == 'purchase' && localProductIds.any((id) => id != null);
}

/// The stock and balance a queued item moves on the phone, until the server's own numbers include it.
class OutboxEffect {
  OutboxEffect.stock(this.refId, Quantity delta) : kind = 'stock', delta = delta.milli;

  OutboxEffect.balance(this.refId, Money delta) : kind = 'balance', delta = delta.cents;

  final String kind;
  final int refId;

  /// Thousandths for stock, agorot for balance.
  final int delta;
}

/// Thrown when the queue already holds [limit] unsynced items (FR-68, BR-12).
class QueueFull implements Exception {
  const QueueFull(this.pending);

  final int pending;
}

/// Counts behind the sync indicator (FR-67).
class OutboxCounts {
  const OutboxCounts({this.pending = 0, this.review = 0, this.stuck = 0});

  final int pending;
  final int review;
  final int stuck;
}

/// R2 local database (doc 16 §2, sqflite / CR-11): the catalog and customer cache, and the FIFO
/// queue of offline sales and payments. A local commit is one SQLite transaction (NFR-05), and
/// shown stock and balances are the server's numbers plus the effects of queued items (an
/// overlay), so nothing is counted twice when the server's own numbers arrive.
class OfflineStore {
  OfflineStore(this._factory, {this._path});

  static const fileName = 'hisbah_offline.db';

  /// D-18 / FR-68.
  static const warnAt = 800;
  static const limit = 1000;

  /// Null where sqflite has no plugin (desktop, web, host tests): offline mode is off there.
  final DatabaseFactory? _factory;
  final String? _path;
  Future<Database>? _db;

  Future<Database> get _database => _db ??= _open();

  Future<Database> _open() async {
    final factory = _factory;
    if (factory == null) throw UnsupportedError('No SQLite on this platform');
    final path = _path ?? '${await factory.getDatabasesPath()}/$fileName';
    return factory.openDatabase(
      path,
      // A given path (tests: an in-memory database) is never shared between stores.
      options: OpenDatabaseOptions(
        version: 3,
        onCreate: (db, _) => _create(db),
        onUpgrade: (db, from, _) async {
          // 2: extra barcodes (flavours). The next sync fetches every product again to fill it.
          if (from < 2) {
            await _createProductBarcodes(db);
            await db.delete('meta', where: "key = 'since.products'");
          }
          // 3: catalog photos kept on the phone (the cached product rows already carry image_url).
          if (from < 3) await _createImages(db);
        },
        singleInstance: _path == null,
      ),
    );
  }

  /// True when SQLite opened (false in a host test without a database, or on a broken device):
  /// the app then behaves as before R2, online only.
  Future<bool> get available async {
    if (_factory == null) return false;
    try {
      await _database;
      return true;
    } catch (_) {
      _db = null;
      return false;
    }
  }

  static Future<void> _create(Database db) async {
    final batch = db.batch()
      ..execute('''
        CREATE TABLE products (
          id INTEGER PRIMARY KEY, search_key TEXT NOT NULL, barcode TEXT, status TEXT NOT NULL,
          stock_milli INTEGER NOT NULL, json TEXT NOT NULL)''')
      ..execute('CREATE INDEX products_barcode ON products (barcode)')
      ..execute('''
        CREATE TABLE customers (
          id INTEGER PRIMARY KEY, search_key TEXT NOT NULL, phone TEXT NOT NULL, status TEXT NOT NULL,
          balance_cents INTEGER NOT NULL, json TEXT NOT NULL)''')
      ..execute('''
        CREATE TABLE outbox (
          seq INTEGER PRIMARY KEY AUTOINCREMENT, ctid TEXT NOT NULL UNIQUE, user_id INTEGER,
          type TEXT NOT NULL, payload TEXT NOT NULL, charged TEXT, occurred_at TEXT NOT NULL,
          state TEXT NOT NULL, summary TEXT, attempts INTEGER NOT NULL DEFAULT 0, last_error TEXT,
          server_id TEXT, flags TEXT, created_at INTEGER NOT NULL, synced_at INTEGER,
          overlay INTEGER NOT NULL DEFAULT 1)''')
      ..execute('CREATE INDEX outbox_state ON outbox (state, seq)')
      ..execute('CREATE TABLE effects (seq INTEGER NOT NULL, kind TEXT NOT NULL, ref_id INTEGER NOT NULL, delta INTEGER NOT NULL)')
      ..execute('CREATE INDEX effects_ref ON effects (kind, ref_id)')
      ..execute('CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT)');
    await batch.commit(noResult: true);
    await _createProductBarcodes(db);
    await _createImages(db);
  }

  /// Catalog photos by URL (the URL carries the photo's version), downloaded once.
  static Future<void> _createImages(Database db) =>
      db.execute('CREATE TABLE images (url TEXT PRIMARY KEY, bytes BLOB NOT NULL, saved_at INTEGER NOT NULL)');

  /// How many photos the phone keeps; the oldest go first.
  static const maxImages = 600;

  Future<Uint8List?> image(String url) async {
    final rows = await (await _database).query('images', columns: ['bytes'], where: 'url = ?', whereArgs: [url]);
    return rows.isEmpty ? null : rows.first['bytes'] as Uint8List;
  }

  /// Keeps [bytes] for [url]; an older version of the same photo (same address, other `?v=`) goes.
  Future<void> putImage(String url, Uint8List bytes) async {
    final db = await _database;
    final address = url.split('?').first;
    await db.transaction((txn) async {
      await txn.delete('images', where: 'url LIKE ? AND url <> ?', whereArgs: ['$address?%', url]);
      await txn.insert('images', {'url': url, 'bytes': bytes, 'saved_at': DateTime.now().millisecondsSinceEpoch},
          conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.rawDelete(
        'DELETE FROM images WHERE url NOT IN (SELECT url FROM images ORDER BY saved_at DESC LIMIT ?)',
        [maxImages],
      );
    });
  }

  /// Extra barcodes of cached products: another flavour or colour sold as the same product.
  static Future<void> _createProductBarcodes(Database db) async {
    await db.execute('CREATE TABLE product_barcodes (barcode TEXT PRIMARY KEY, product_id INTEGER NOT NULL)');
    await db.execute('CREATE INDEX product_barcodes_product ON product_barcodes (product_id)');
  }

  /// A product whose own barcode or one of whose extra barcodes is the bound code.
  static const _barcodeMatch = '(p.barcode = ? OR p.id IN (SELECT product_id FROM product_barcodes WHERE barcode = ?))';

  // ---- meta ----

  Future<String?> meta(String key) async {
    final rows = await (await _database).query('meta', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<void> setMeta(String key, String? value) async {
    final db = await _database;
    if (value == null) {
      await db.delete('meta', where: 'key = ?', whereArgs: [key]);
    } else {
      await db.insert('meta', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  /// One id per installation, sent with every batch.
  Future<String> deviceId() async {
    final existing = await meta('device_id');
    if (existing != null) return existing;
    final id = IdempotencyKeyStore.newUuid();
    await setMeta('device_id', id);
    return id;
  }

  /// The cache belongs to one store: another store signing in on this phone starts from empty.
  /// Queued items are kept (logout is refused while any are pending).
  Future<void> useStore(int storeId) async {
    if (await meta('store_id') == '$storeId') return;
    await clearCatalog();
    await setMeta('store_id', '$storeId');
  }

  Future<void> clearCatalog() async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete('products');
      await txn.delete('product_barcodes');
      await txn.delete('customers');
      await txn.delete('meta', where: "key LIKE 'since.%' OR key = 'store_id'");
    });
  }

  /// Guest mode: the sample shop is deleted, so what [userId] queued there goes too (and its
  /// effects on the cached stock and balances).
  Future<void> dropQueueOf(int userId) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.rawDelete('DELETE FROM effects WHERE seq IN (SELECT seq FROM outbox WHERE user_id = ?)', [userId]);
      await txn.delete('outbox', where: 'user_id = ?', whereArgs: [userId]);
    });
  }

  // ---- catalog cache (sync-down) ----

  Future<void> upsertProducts(List<Map<String, dynamic>> rows) async {
    final db = await _database;
    final batch = db.batch();
    for (final row in rows) {
      batch.insert('products', {
        'id': row['id'],
        // 2.0: a medicine is found offline by its active ingredient too.
        'search_key': searchKey('${row['name'] ?? ''} ${row['generic_name'] ?? ''}'.trim()),
        'barcode': row['barcode'],
        'status': row['status'] ?? 'active',
        'stock_milli': Quantity.parse(row['current_stock'] ?? 0).milli,
        'json': jsonEncode(row),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      // Only a row that carries the list replaces it (every product feed the phone caches does).
      final extra = row['barcodes'];
      if (extra is List) {
        batch.delete('product_barcodes', where: 'product_id = ?', whereArgs: [row['id']]);
        for (final code in extra) {
          batch.insert('product_barcodes', {'barcode': '$code', 'product_id': row['id']}, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }
    }
    await batch.commit(noResult: true);
  }

  Future<void> upsertCustomers(List<Map<String, dynamic>> rows) async {
    final db = await _database;
    final batch = db.batch();
    for (final row in rows) {
      if (row['deleted'] == true) {
        batch.delete('customers', where: 'id = ?', whereArgs: [row['id']]);
        continue;
      }
      batch.insert('customers', {
        'id': row['id'],
        'search_key': searchKey(row['name'] as String? ?? ''),
        'phone': row['phone'] ?? '',
        'status': row['status'] ?? 'active',
        // Net: what they owe less the credit they hold (below zero = the shop holds money for them).
        'balance_cents': Money.parse('${row['balance'] ?? '0.00'}').cents - Money.parse('${row['credit'] ?? '0.00'}').cents,
        'json': jsonEncode(row),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  static const _stockOverlay = '''
    p.stock_milli + COALESCE((SELECT SUM(e.delta) FROM effects e JOIN outbox o ON o.seq = e.seq
      WHERE e.kind = 'stock' AND e.ref_id = p.id AND o.overlay = 1), 0)''';

  static const _balanceOverlay = '''
    c.balance_cents + COALESCE((SELECT SUM(e.delta) FROM effects e JOIN outbox o ON o.seq = e.seq
      WHERE e.kind = 'balance' AND e.ref_id = c.id AND o.overlay = 1), 0)''';

  /// NFR-03: active products whose name contains [query] or whose barcode is exactly [query].
  Future<List<Product>> searchProducts(String query, {int limit = 50}) async {
    final q = query.trim();
    final rows = await (await _database).rawQuery(
      'SELECT p.json, $_stockOverlay AS stock FROM products p '
      "WHERE p.status = 'active' ${q.isEmpty ? '' : 'AND (p.search_key LIKE ? OR $_barcodeMatch)'} "
      'ORDER BY p.search_key LIMIT ?',
      [if (q.isNotEmpty) ...['%${searchKey(q)}%', q, q], limit],
    );
    return [for (final row in rows) _product(row)];
  }

  Future<Product?> productByBarcode(String barcode) async {
    final rows = await (await _database).rawQuery(
      "SELECT p.json, $_stockOverlay AS stock FROM products p WHERE $_barcodeMatch AND p.status = 'active' LIMIT 1",
      [barcode.trim(), barcode.trim()],
    );
    return rows.isEmpty ? null : _product(rows.first);
  }

  /// By name or phone; [all] includes inactive customers (the customer tab).
  Future<List<Customer>> searchCustomers(String query, {bool all = false, int limit = 30}) async {
    final q = query.trim();
    final phone = q.replaceAll(RegExp(r'\s+'), '');
    final rows = await (await _database).rawQuery(
      'SELECT c.json, $_balanceOverlay AS balance FROM customers c WHERE 1 = 1 '
      "${all ? '' : "AND c.status = 'active' "}"
      "${q.isEmpty ? '' : 'AND (c.search_key LIKE ? OR c.phone LIKE ?) '}"
      'ORDER BY c.id DESC LIMIT ?',
      [if (q.isNotEmpty) ...['%${searchKey(q)}%', '%$phone%'], limit],
    );
    return [for (final row in rows) _customer(row)];
  }

  Future<Customer?> customer(int id) async {
    final rows = await (await _database).rawQuery(
      'SELECT c.json, $_balanceOverlay AS balance FROM customers c WHERE c.id = ?',
      [id],
    );
    return rows.isEmpty ? null : _customer(rows.first);
  }

  static Product _product(Map<String, Object?> row) {
    final json = jsonDecode(row['json']! as String) as Map<String, dynamic>;
    final product = Product.fromJson(json);
    final stock = Quantity.milli(row['stock']! as int);
    return Product(
      id: product.id,
      name: product.name,
      barcode: product.barcode,
      unit: product.unit,
      sellingPrice: product.sellingPrice,
      costPrice: product.costPrice,
      currentStock: stock,
      minimumStock: product.minimumStock,
      isLowStock: stock <= product.minimumStock,
      isActive: product.isActive,
      packSize: product.packSize,
      packPrice: product.packPrice,
      caseSize: product.caseSize,
    );
  }

  static Customer _customer(Map<String, Object?> row) {
    final json = jsonDecode(row['json']! as String) as Map<String, dynamic>;
    return Customer.fromNet(json, Money.cents(row['balance']! as int));
  }

  // ---- outbox (offline writes) ----

  /// US-1103 local commit: the queued item and its stock / balance effects in one transaction.
  /// Refused at [limit] unsynced items (BR-12); nothing is ever dropped to make room.
  Future<OutboxItem> enqueue({
    required String clientTransactionId,
    required int? userId,
    required String type,
    required Map<String, dynamic> payload,
    required Map<String, dynamic> summary,
    required List<OutboxEffect> effects,
    List<Map<String, dynamic>> charged = const [],
    DateTime? occurredAt,
    List<Map<String, dynamic>> products = const [],
  }) async {
    final db = await _database;
    final at = occurredAt ?? DateTime.now();
    return db.transaction((txn) async {
      final pending = Sqflite.firstIntValue(
            await txn.rawQuery("SELECT COUNT(*) FROM outbox WHERE state = 'pending'"),
          ) ??
          0;
      if (pending >= limit) throw QueueFull(pending);

      final seq = await txn.insert('outbox', {
        'ctid': clientTransactionId,
        'user_id': userId,
        'type': type,
        'payload': jsonEncode(payload),
        'charged': jsonEncode(charged),
        'occurred_at': _iso(at),
        'state': OutboxState.pending.name,
        'summary': jsonEncode(summary),
        'created_at': DateTime.now().microsecondsSinceEpoch,
      });
      for (final effect in effects) {
        await txn.insert('effects', {'seq': seq, 'kind': effect.kind, 'ref_id': effect.refId, 'delta': effect.delta});
      }
      for (final product in products) {
        await _putProduct(txn, product);
      }
      final rows = await txn.query('outbox', where: 'seq = ?', whereArgs: [seq]);
      return OutboxItem._fromRow(rows.first);
    });
  }

  // ---- products received on the phone (a delivery queued offline) ----

  /// An id for a product first received without internet: negative, so it never meets a server id.
  Future<int> newLocalProductId() async {
    final next = int.parse(await meta('local_product_seq') ?? '0') + 1;
    await setMeta('local_product_seq', '$next');
    return -next;
  }

  /// A new product (negative id) joins the catalog with no stock of its own (the delivery's effect
  /// carries it); a known one takes the delivery's prices and carton and is active again.
  static Future<void> _putProduct(DatabaseExecutor db, Map<String, dynamic> product) async {
    final id = product['id'] as int;
    final rows = await db.query('products', columns: ['json'], where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) {
      if (id >= 0) return; // not cached: the next refresh brings it
      await db.insert('products', {
        'id': id,
        'search_key': searchKey(product['name'] as String? ?? ''),
        'barcode': product['barcode'],
        'status': 'active',
        'stock_milli': 0,
        'json': jsonEncode({...product, 'current_stock': '0', 'status': 'active'}),
      });
      return;
    }
    final merged = {...jsonDecode(rows.first['json']! as String) as Map<String, dynamic>, ...product, 'id': id};
    merged.remove('current_stock');
    final old = jsonDecode(rows.first['json']! as String) as Map<String, dynamic>;
    merged['current_stock'] = old['current_stock'];
    await db.update('products', {'status': 'active', 'json': jsonEncode(merged)}, where: 'id = ?', whereArgs: [id]);
  }

  /// The server created the delivery's new products: the phone's ids become the real ones in the
  /// catalog, in the stock effects, and in every queued item not sent yet.
  Future<void> mapProducts(Map<int, int> ids) async {
    if (ids.isEmpty) return;
    final db = await _database;
    await db.transaction((txn) async {
      for (final MapEntry(key: local, value: real) in ids.entries) {
        await txn.update('effects', {'ref_id': real}, where: "kind = 'stock' AND ref_id = ?", whereArgs: [local]);
        final rows = await txn.query('products', where: 'id = ?', whereArgs: [local]);
        final known = await txn.query('products', columns: ['id'], where: 'id = ?', whereArgs: [real]);
        if (rows.isNotEmpty && known.isEmpty) {
          final json = jsonDecode(rows.first['json']! as String) as Map<String, dynamic>;
          await txn.update(
            'products',
            {'id': real, 'json': jsonEncode({...json, 'id': real})},
            where: 'id = ?',
            whereArgs: [local],
          );
        } else {
          await txn.delete('products', where: 'id = ?', whereArgs: [local]);
        }
        await txn.insert('meta', {'key': 'product.$local', 'value': '$real'}, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await _rewritePending(txn);
    });
  }

  /// A delivery the server held: the products it would have created leave the catalog. Sales of
  /// them stay queued and are held on the server too, for the manager to see.
  Future<void> dropLocalProducts(Iterable<int> ids) async {
    final local = [for (final id in ids) if (id < 0) id];
    if (local.isEmpty) return;
    await (await _database).delete('products', where: 'id IN (${List.filled(local.length, '?').join(', ')})', whereArgs: local);
  }

  /// Queued items still carrying a phone id whose real id is known get the real one, so an item is
  /// never sent with a product the server does not have.
  Future<void> rewritePendingIds() async {
    final db = await _database;
    await db.transaction(_rewritePending);
  }

  static Future<void> _rewritePending(Transaction txn) async {
    final rows = await txn.query('meta', where: "key LIKE 'product.-%'");
    if (rows.isEmpty) return;
    final ids = {for (final row in rows) int.parse((row['key']! as String).substring(8)): int.parse(row['value']! as String)};
    int? swap(Object? id) => id is num && id < 0 ? ids[id.toInt()] : null;

    final pending = await txn.query('outbox', columns: ['seq', 'payload', 'charged'], where: "state = 'pending'");
    for (final row in pending) {
      var changed = false;
      final payload = jsonDecode(row['payload']! as String) as Map<String, dynamic>;
      final charged = jsonDecode(row['charged'] as String? ?? '[]') as List<dynamic>;
      for (final list in [payload['items'], payload['lines'], charged]) {
        if (list is! List) continue;
        for (final line in list) {
          if (line is! Map<String, dynamic>) continue;
          final real = swap(line['product_id']);
          if (real != null) {
            line['product_id'] = real;
            changed = true;
          }
        }
      }
      if (changed) {
        await txn.update(
          'outbox',
          {'payload': jsonEncode(payload), 'charged': jsonEncode(charged)},
          where: 'seq = ?',
          whereArgs: [row['seq']],
        );
      }
    }
  }

  /// The oldest pending items of [userId], in FIFO order; only of [types] when given (the free debt
  /// notebook sends repayments and keeps queued sales until the store has a subscription again).
  Future<List<OutboxItem>> pending({int? userId, int limit = 50, Set<String>? types}) async {
    final rows = await (await _database).query(
      'outbox',
      where:
          "state = 'pending'${userId == null ? '' : ' AND user_id = ?'}"
          "${types == null ? '' : ' AND type IN (${List.filled(types.length, '?').join(', ')})'}",
      whereArgs: [?userId, ...?types],
      orderBy: 'seq',
      limit: limit,
    );
    return [for (final row in rows) OutboxItem._fromRow(row)];
  }

  /// The sync screen (SCR-M-16): pending and held items, newest first.
  Future<List<OutboxItem>> items({required Set<OutboxState> states, int limit = 200}) async {
    final rows = await (await _database).query(
      'outbox',
      where: 'state IN (${List.filled(states.length, '?').join(', ')})',
      whereArgs: [for (final s in states) s.name],
      orderBy: 'seq DESC',
      limit: limit,
    );
    return [for (final row in rows) OutboxItem._fromRow(row)];
  }

  Future<OutboxCounts> counts() async {
    final rows = await (await _database).rawQuery(
      "SELECT SUM(state = 'pending') AS pending, SUM(state = 'review') AS review, "
      "SUM(state = 'pending' AND attempts > 10) AS stuck FROM outbox",
    );
    final row = rows.first;
    return OutboxCounts(
      pending: (row['pending'] as int?) ?? 0,
      review: (row['review'] as int?) ?? 0,
      stuck: (row['stuck'] as int?) ?? 0,
    );
  }

  /// When the oldest sale or payment still waiting to be sent happened (null: nothing waits).
  Future<DateTime?> oldestPendingAt() async {
    final rows = await (await _database).rawQuery("SELECT MIN(occurred_at) AS oldest FROM outbox WHERE state = 'pending'");
    final oldest = rows.first['oldest'] as String?;
    return oldest == null ? null : DateTime.tryParse(oldest)?.toLocal();
  }

  /// The server answered for this item: applied / duplicate / flagged → done; held → review.
  Future<void> settle(String clientTransactionId, {required OutboxState state, String? serverId, List<String> flags = const [], String? error}) async {
    await (await _database).update(
      'outbox',
      {
        'state': state.name,
        'server_id': serverId,
        'flags': jsonEncode(flags),
        'last_error': error,
        'synced_at': DateTime.now().microsecondsSinceEpoch,
      },
      where: 'ctid = ?',
      whereArgs: [clientTransactionId],
    );
  }

  /// A technical failure: the item stays pending and counts towards "stuck" (D-18).
  Future<void> failed(Iterable<String> clientTransactionIds, String error) async {
    final ids = clientTransactionIds.toList();
    if (ids.isEmpty) return;
    await (await _database).rawUpdate(
      'UPDATE outbox SET attempts = attempts + 1, last_error = ? WHERE ctid IN (${List.filled(ids.length, '?').join(', ')})',
      [error, ...ids],
    );
  }

  /// A refresh that started at [refreshStartedAt] already holds the server's numbers for every
  /// item answered before it, so their local effects stop counting. Old answered items are pruned.
  Future<void> releaseEffects(DateTime refreshStartedAt) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.rawUpdate(
        "UPDATE outbox SET overlay = 0 WHERE state != 'pending' AND synced_at IS NOT NULL AND synced_at <= ?",
        [refreshStartedAt.microsecondsSinceEpoch],
      );
      final cutoff = DateTime.now().subtract(const Duration(days: 7)).microsecondsSinceEpoch;
      await txn.rawDelete(
        "DELETE FROM effects WHERE seq IN (SELECT seq FROM outbox WHERE state = 'done' AND overlay = 0 AND synced_at < ?)",
        [cutoff],
      );
      await txn.rawDelete("DELETE FROM outbox WHERE state = 'done' AND overlay = 0 AND synced_at < ?", [cutoff]);
    });
  }

  Future<void> close() async {
    final db = _db;
    _db = null;
    if (db != null) await (await db).close();
  }

  /// The business time as sent to the server (BR-08).
  static String _iso(DateTime value) => value.toUtc().toIso8601String();

  /// Lower case, without tashkeel or tatweel, with one alef / yaa / haa form: «أحمد» finds «احمد».
  static String searchKey(String text) => text
      .toLowerCase()
      .replaceAll(RegExp('[ً-ْٰـ]'), '')
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .trim();
}
