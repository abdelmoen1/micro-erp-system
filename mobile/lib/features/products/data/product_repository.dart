import '../../../core/api/api_client.dart';
import '../../../core/api/api_failure.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/offline/offline_fallback.dart';
import '../domain/product.dart';

/// Read side of the product API for the POS (T-1301-7: scan → lookup) and low-stock lists.
/// The camera scanner itself waits for the US-1305 spike; any barcode source calls [lookupByBarcode].
class ProductRepository {
  ProductRepository(this._api, {OfflineReads? offline}) : _offline = offline ?? OfflineReads(null, () => true);

  final ApiClient _api;

  /// R2: the local catalog when the server cannot be reached (US-1102).
  final OfflineReads _offline;

  /// The active product of my store with this barcode, or null when there is none
  /// (404, also for inactive products: US-0401 AC3). Other failures are thrown.
  Future<Product?> lookupByBarcode(String barcode) async {
    final code = barcode.trim();
    if (code.isEmpty) return null;
    return _offline.read(() async {
      try {
        final body = await _api.get('/products/lookup', query: {'barcode': code});
        return Product.fromJson(body['data'] as Map<String, dynamic>);
      } on NotFound {
        return null;
      }
    }, (local) => local.productByBarcode(code));
  }

  /// Shared catalog, before adding a product: my store's product with this barcode (any status)
  /// and the platform-wide item another store already saved. Either may be null.
  Future<CatalogMatch> catalogLookup(String barcode) async {
    final body = await _api.get('/products/catalog-lookup', query: {'barcode': barcode.trim()});
    final data = body['data'] as Map<String, dynamic>;
    final product = data['product'] as Map<String, dynamic>?;
    final item = data['catalog_product'] as Map<String, dynamic>?;
    return CatalogMatch(
      product: product == null ? null : Product.fromJson(product),
      catalogName: item?['name'] as String?,
      catalogUnit: item == null ? null : ProductUnit.fromApi(item['unit']),
    );
  }

  /// Active products whose name contains [query] (or whose barcode is exactly [query]), by name.
  /// M-02 «بحث بالاسم».
  Future<List<Product>> search(String query) async {
    final q = query.trim();
    return _offline.read(() async {
      final body = await _api.get('/products', query: {if (q.isNotEmpty) 'search': q});
      final data = body['data'] as List<dynamic>? ?? const [];
      return [for (final row in data) Product.fromJson(row as Map<String, dynamic>)];
    }, (local) => local.searchProducts(q));
  }

  /// «قيمة البضاعة في المخزن»: the goods on the shelf at cost and at selling prices. Owner / Manager.
  Future<StockValue> stockValue() async {
    final body = await _api.get('/products/stock-value');
    return StockValue.fromJson(body['data'] as Map<String, dynamic>? ?? const {});
  }

  /// Active products at or below their threshold, lowest stock first (US-0403). First page.
  Future<List<Product>> lowStock() async {
    final body = await _api.get('/products/low-stock');
    final data = body['data'] as List<dynamic>? ?? const [];
    return [for (final row in data) Product.fromJson(row as Map<String, dynamic>)];
  }

  /// M-11: active products by name or barcode; [stock] narrows to `low` or `negative`.
  /// `stock`: low / negative. `inactive`: the stopped products instead of the active ones.
  Future<List<Product>> list({String query = '', String? stock, bool inactive = false, String? category}) async {
    final q = query.trim();
    Future<List<Product>> remote() async {
      final body = await _api.get(
        '/products',
        query: {'per_page': 50, if (q.isNotEmpty) 'search': q, 'stock': ?stock, if (inactive) 'status': 'inactive', 'category': ?category},
      );
      final data = body['data'] as List<dynamic>? ?? const [];
      return [for (final row in data) Product.fromJson(row as Map<String, dynamic>)];
    }

    // Offline, the plain list comes from the cache; the stock filters need the server.
    if (stock != null || inactive) return remote();
    return _offline.read(remote, (local) async {
      final rows = await local.searchProducts(q);
      return category == null ? rows : [for (final p in rows) if (p.category == category) p];
    });
  }

  Future<Product> product(int id) async {
    final body = await _api.get('/products/$id');
    return Product.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// The product's stock ledger, newest first (every role may read it). First 20 movements.
  Future<List<StockMove>> movements(int productId) async {
    final body = await _api.get('/products/$productId/movements');
    return [for (final row in body['data'] as List<dynamic>? ?? const []) StockMove.fromJson(row as Map<String, dynamic>)];
  }

  /// PATCH /products/{id} (Owner / Manager): only the fields given change; the stock never does
  /// (it moves by sales and adjustments only).
  Future<Product> update(int id, Map<String, Object?> fields) async {
    final body = await _api.patch('/products/$id', body: fields);
    return Product.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// Another flavour or colour of the product: [barcode] finds it from now on (Owner / Manager,
  /// online only). A barcode another product has comes back as `ValidationFailed` naming it.
  Future<Product> addBarcode(int id, String barcode) async {
    final body = await _api.post('/products/$id/barcodes', body: {'barcode': barcode.trim()});
    final product = Product.fromJson(body['product'] as Map<String, dynamic>);
    await _cache(product);
    return product;
  }

  Future<Product> removeBarcode(int id, String barcode) async {
    final body = await _api.delete('/products/$id/barcodes/${Uri.encodeComponent(barcode)}');
    final product = Product.fromJson(body['product'] as Map<String, dynamic>);
    await _cache(product);
    return product;
  }

  /// The phone's catalog learns the change at once, so the till finds the barcode offline too.
  Future<void> _cache(Product product) async {
    final local = _offline.local;
    if (local != null && await local.available) await local.upsertProducts([product.toJson()]);
  }

  /// Stops selling the product; its history stays.
  Future<void> deactivate(int id) => _api.post('/products/$id/deactivate');

  /// FR-16: a stopped product comes back as it was (price, stock, carton).
  Future<void> reactivate(int id) => _api.patch('/products/$id', body: {'status': 'active'});

  /// DELETE /products/{id}: only a product nothing refers to; the server answers 409
  /// PRODUCT_IN_USE otherwise, and the product can only be stopped.
  Future<void> delete(int id) => _api.delete('/products/$id');

  /// Products sold below zero, with their last sales, for the owner's review (D-27).
  Future<List<NegativeStockItem>> negativeStock() async {
    final body = await _api.get('/products/negative-stock');
    return [
      for (final row in body['data'] as List<dynamic>? ?? const [])
        NegativeStockItem.fromJson(row as Map<String, dynamic>),
    ];
  }

  /// S3 · QR add: POST /products (Owner / Manager). Field problems come back as `ValidationFailed`
  /// (a barcode already used, a fraction for a piece product, …) and an employee gets `Forbidden`.
  Future<Product> create(NewProduct draft) async {
    final body = await _api.post('/products', body: draft.toJson());
    return Product.fromJson((body['data'] ?? body['product']) as Map<String, dynamic>);
  }

  // ---- 2.0: a clothing model's sizes and colours ----

  /// Every size and colour of [productId]'s model, the model's first row first.
  Future<List<Product>> variants(int productId) async {
    final body = await _api.get('/products/$productId/variants');
    return [for (final row in body['data'] as List<dynamic>? ?? const []) Product.fromJson(row as Map<String, dynamic>)];
  }

  /// Adds every missing size × colour (Owner / Manager); the phone's catalog learns them at once.
  Future<List<Product>> addVariants(int productId, {List<String> sizes = const [], List<String> colors = const []}) async {
    final body = await _api.post('/products/$productId/variants', body: {'sizes': sizes, 'colors': colors});
    final group = [for (final row in body['data'] as List<dynamic>? ?? const []) Product.fromJson(row as Map<String, dynamic>)];
    final local = _offline.local;
    if (local != null && await local.available) await local.upsertProducts([for (final p in group) p.toJson()]);
    return group;
  }

  // ---- 2.0: expiry dates (pharmacies, perfume shops) ----

  Future<List<ExpiryBatch>> batches(int productId) async {
    final body = await _api.get('/products/$productId/batches');
    return [for (final row in body['data'] as List<dynamic>? ?? const []) ExpiryBatch.fromJson(row as Map<String, dynamic>)];
  }

  /// [expiryDate] as YYYY-MM-DD; [quantity] in the product's unit.
  Future<List<ExpiryBatch>> addBatch(int productId, {required String expiryDate, required String quantity}) async {
    final body = await _api.post('/products/$productId/batches', body: {'expiry_date': expiryDate, 'quantity': quantity});
    return [for (final row in body['data'] as List<dynamic>? ?? const []) ExpiryBatch.fromJson(row as Map<String, dynamic>)];
  }

  Future<void> removeBatch(int productId, int batchId) => _api.delete('/products/$productId/batches/$batchId');

  /// Goods on the shelf that expire within [days] (or already did), soonest first.
  Future<List<ExpiringItem>> expiring({int days = 60}) async {
    final body = await _api.get('/products/expiring', query: {'days': days});
    return [for (final row in body['data'] as List<dynamic>? ?? const []) ExpiringItem.fromJson(row as Map<String, dynamic>)];
  }
}

/// Goods of one product that came with one expiry date, and what is still on the shelf of them.
class ExpiryBatch {
  const ExpiryBatch({
    required this.id,
    required this.expiryDate,
    required this.quantity,
    required this.remaining,
    required this.daysLeft,
  });

  factory ExpiryBatch.fromJson(Map<String, dynamic> json) => ExpiryBatch(
    id: (json['id'] as num).toInt(),
    expiryDate: json['expiry_date'] as String? ?? '',
    quantity: '${json['quantity'] ?? '0'}',
    remaining: '${json['remaining'] ?? '0'}',
    daysLeft: (json['days_left'] as num?)?.toInt() ?? 0,
  );

  final int id;

  /// YYYY-MM-DD.
  final String expiryDate;
  final String quantity;
  final String remaining;

  /// Negative once expired.
  final int daysLeft;

  bool get expired => daysLeft < 0;

  bool get nothingLeft => Quantity.parse(remaining).isZero;
}

/// A row of «قرب تنتهي صلاحيتها»: the product and the batch that expires soon.
class ExpiringItem {
  const ExpiringItem({required this.product, required this.batch});

  factory ExpiringItem.fromJson(Map<String, dynamic> json) => ExpiringItem(
    product: Product.fromJson(json['product'] as Map<String, dynamic>),
    batch: ExpiryBatch.fromJson(json),
  );

  final Product product;
  final ExpiryBatch batch;
}

/// GET /products/catalog-lookup: [product] is already in my store; otherwise [catalogName] and
/// [catalogUnit] are the shared details to prefill (the price, cost and stock stay the store's).
class CatalogMatch {
  const CatalogMatch({this.product, this.catalogName, this.catalogUnit});

  final Product? product;
  final String? catalogName;
  final ProductUnit? catalogUnit;

  bool get inCatalog => catalogName != null;
}

/// The fields of POST /products, as the owner confirmed them on the form.
class NewProduct {
  const NewProduct({
    required this.name,
    required this.unit,
    required this.sellingPrice,
    required this.currentStock,
    this.barcode,
    this.costPrice,
    this.minimumStock,
    this.packSize,
    this.packPrice,
    this.genericName,
  });

  final String name;

  /// 2.0: a medicine's active ingredient.
  final String? genericName;
  final String? barcode;
  final ProductUnit unit;
  final String sellingPrice;
  final String? costPrice;
  final String currentStock;
  final String? minimumStock;

  /// Wholesale carton, sent only as a pair (piece products): pieces per carton and the carton price.
  final String? packSize;
  final String? packPrice;

  bool get _hasPack => (packSize?.trim().isNotEmpty ?? false) && (packPrice?.trim().isNotEmpty ?? false);

  Map<String, Object?> toJson() => {
    'name': name.trim(),
    'barcode': ?(barcode?.trim().isEmpty ?? true ? null : barcode!.trim()),
    'unit': unit.apiValue,
    'selling_price': sellingPrice.trim(),
    'cost_price': ?(costPrice?.trim().isEmpty ?? true ? null : costPrice!.trim()),
    'current_stock': currentStock.trim(),
    'generic_name': ?(genericName?.trim().isEmpty ?? true ? null : genericName!.trim()),
    'minimum_stock': ?(minimumStock?.trim().isEmpty ?? true ? null : minimumStock!.trim()),
    if (_hasPack && unit == ProductUnit.piece) ...{'pack_size': packSize!.trim(), 'pack_price': packPrice!.trim()},
  };
}

/// One line of a product's stock ledger (GET /products/{id}/movements).
class StockMove {
  const StockMove({
    required this.type,
    required this.quantity,
    required this.balanceAfter,
    this.reason,
    this.invoiceId,
    this.createdAt,
  });

  factory StockMove.fromJson(Map<String, dynamic> json) => StockMove(
    type: json['type'] as String? ?? '',
    quantity: Quantity.parse(json['quantity'] ?? '0'),
    balanceAfter: Quantity.parse(json['balance_after'] ?? '0'),
    reason: json['reason'] as String?,
    invoiceId: json['reference_type'] == 'invoice' ? (json['reference_id'] as num?)?.toInt() : null,
    createdAt: DateTime.tryParse(json['created_at'] as String? ?? '')?.toLocal(),
  );

  /// `opening`, `sale`, `sale_void`, `sale_return`, `purchase`, `purchase_return`, `adjustment_in`, `adjustment_out`.
  final String type;

  /// Signed: negative when stock left the shelf.
  final Quantity quantity;
  final Quantity balanceAfter;
  final String? reason;
  final int? invoiceId;
  final DateTime? createdAt;
}

/// What the goods in stock are worth: stock above zero × cost price, and × selling price. Products
/// without a cost price are left out of [costValue] and counted in [missingCostCount].
class StockValue {
  const StockValue({required this.costValue, required this.sellingValue, required this.productsCount, required this.missingCostCount});

  factory StockValue.fromJson(Map<String, dynamic> json) => StockValue(
    costValue: Money.parse(json['cost_value'] as String? ?? '0'),
    sellingValue: Money.parse(json['selling_value'] as String? ?? '0'),
    productsCount: (json['products_count'] as num?)?.toInt() ?? 0,
    missingCostCount: (json['missing_cost_count'] as num?)?.toInt() ?? 0,
  );

  final Money costValue;
  final Money sellingValue;
  final int productsCount;
  final int missingCostCount;
}

/// A product sold below zero and its latest sales (who sold how much, the balance after).
class NegativeStockItem {
  const NegativeStockItem({required this.product, required this.sales});

  factory NegativeStockItem.fromJson(Map<String, dynamic> json) => NegativeStockItem(
    product: Product.fromJson(json['product'] as Map<String, dynamic>),
    sales: [
      for (final s in json['sales'] as List<dynamic>? ?? const [])
        (
          invoiceId: ((s as Map<String, dynamic>)['invoice_id'] as num?)?.toInt(),
          quantity: s['quantity'] as String? ?? '',
          by: s['created_by'] as String?,
          at: DateTime.tryParse(s['created_at'] as String? ?? '')?.toLocal(),
        ),
    ],
  );

  final Product product;
  final List<({int? invoiceId, String quantity, String? by, DateTime? at})> sales;
}
