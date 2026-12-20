import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_failure.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/offline/offline_fallback.dart';
import '../../../core/providers.dart';
import '../../products/data/product_repository.dart';
import '../../products/domain/product.dart';
import '../domain/clothing.dart';

/// 2.0 clothing shops: the API calls that work on a whole model (docs/api: /clothing/*,
/// /products/{id}/model, /products/{id}/variants/barcodes). What comes back is kept in the phone's
/// catalog right away, so the till scans a new barcode or sells at a new price even offline.
class ClothingRepository {
  ClothingRepository(this._api, this._products, {OfflineReads? offline})
    : _offline = offline ?? OfflineReads(null, () => true);

  final ApiClient _api;
  final ProductRepository _products;
  final OfflineReads _offline;

  /// Every size and colour of [product]'s model. Offline: the model's rows the phone knows.
  Future<ClothingModel> model(Product product) async {
    final group = product.groupId;
    if (group == null) return ClothingModel.of([product]);
    final rows = await _offline.read(
      () => _products.variants(product.id),
      (local) async => [
        for (final p in await local.searchProducts(ClothingModel.baseName(product), limit: 200))
          if (p.groupId == group) p,
      ],
    );
    return ClothingModel.of(rows.isEmpty ? [product] : rows);
  }

  /// A new model's first row (no size or colour yet, no stock: the goods are counted in when they
  /// arrive). One piece left of a size is already worth a warning in a clothing shop.
  Future<Product> createModel({
    required String name,
    required String sellingPrice,
    String? costPrice,
    String? category,
    String? season,
  }) async {
    final body = await _api.post(
      '/products',
      body: {
        'name': name.trim(),
        'unit': ProductUnit.piece.apiValue,
        'selling_price': sellingPrice.trim(),
        'cost_price': ?costPrice,
        'current_stock': '0',
        'minimum_stock': '1',
        'category': ?category,
        'season': ?season,
      },
    );
    final product = Product.fromJson((body['data'] ?? body['product']) as Map<String, dynamic>);
    final local = _offline.local;
    if (local != null && await local.available) await local.upsertProducts([product.toJson()]);
    return product;
  }

  /// Adds sizes and colours to the model (each new one gets its own barcode on the server).
  Future<List<Product>> addSizes(int productId, {List<String> sizes = const [], List<String> colors = const []}) =>
      _products.addVariants(productId, sizes: sizes, colors: colors);

  /// Gives every size and colour without a barcode the shop's own one (for labels).
  Future<List<Product>> ensureBarcodes(int productId) async {
    final body = await _api.post('/products/$productId/variants/barcodes');
    return _keep(body);
  }

  /// Name, prices, section or season of the whole model.
  Future<List<Product>> updateModel(int productId, Map<String, Object?> fields) async {
    final body = await _api.patch('/products/$productId/model', body: fields);
    return _keep(body);
  }

  /// [percent] % off a model ([groupId]), a [category] or a [season]. Returns how many items changed.
  /// The changed items are saved on the phone at once, so the till sells at the new price offline too.
  Future<int> markdown({required int percent, int? groupId, String? category, String? season}) async {
    final body = await _api.post(
      '/clothing/markdown',
      body: {'percent': percent, 'group_id': ?groupId, 'category': ?category, 'season': ?season},
    );
    return _keepChanged(body);
  }

  Future<int> endMarkdown({int? groupId, String? category, String? season}) async {
    final body = await _api.post(
      '/clothing/markdown/end',
      body: {'group_id': ?groupId, 'category': ?category, 'season': ?season},
    );
    return _keepChanged(body);
  }

  Future<int> _keepChanged(Map<String, dynamic> body) async {
    final data = body['data'] as Map<String, dynamic>? ?? const {};
    await _keep({'data': data['products'] ?? const []});
    return (data['changed'] as num?)?.toInt() ?? 0;
  }

  /// The store's sections and seasons, most used first. Offline: none.
  Future<({List<String> categories, List<String> seasons})> labels() async {
    try {
      final body = await _api.get('/clothing/labels');
      final data = body['data'] as Map<String, dynamic>? ?? const {};
      return (
        categories: [for (final c in data['categories'] as List<dynamic>? ?? const []) '$c'],
        seasons: [for (final s in data['seasons'] as List<dynamic>? ?? const []) '$s'],
      );
    } on NetworkFailure {
      return (categories: const <String>[], seasons: const <String>[]);
    }
  }

  Future<ClothingReport> report({int slowDays = 60}) async {
    final body = await _api.get('/clothing/report', query: {'slow_days': slowDays});
    return ClothingReport.fromJson(body['data'] as Map<String, dynamic>? ?? const {});
  }

  Future<List<Product>> _keep(Map<String, dynamic> body) async {
    final rows = [for (final row in body['data'] as List<dynamic>? ?? const []) Product.fromJson(row as Map<String, dynamic>)];
    final local = _offline.local;
    if (local != null && await local.available) await local.upsertProducts([for (final p in rows) p.toJson()]);
    return rows;
  }
}

final clothingRepositoryProvider = Provider<ClothingRepository>(
  (ref) => ClothingRepository(
    ref.watch(apiClientProvider),
    ref.watch(productRepositoryProvider),
    offline: ref.watch(offlineReadsProvider),
  ),
);
