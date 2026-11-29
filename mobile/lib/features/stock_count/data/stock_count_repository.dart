import '../../../core/api/api_client.dart';
import '../../../core/api/api_failure.dart';
import '../../../core/api/idempotency_key_store.dart';
import '../../../core/money/fixed_point.dart';
import '../../products/domain/product.dart';
import '../../sale/data/sale_repository.dart';
import '../domain/stock_count.dart';

/// /stock-counts (owner / manager): the full shop count. Every write carries an Idempotency-Key
/// kept for its [operationId], so a retry after a timeout never counts or closes twice.
class StockCountRepository {
  StockCountRepository(this._api, this._keys);

  final ApiClient _api;
  final IdempotencyKeyStore _keys;

  Future<CountStatus> current() async => CountStatus.fromJson(await _api.get('/stock-counts/current'));

  Future<CountState> show(int id) async => CountState.fromJson(await _api.get('/stock-counts/$id'));

  Future<CountState> start(CountKind kind, {required String operationId}) async =>
      CountState.fromJson(await _write(operationId, '/stock-counts', {'kind': kind.apiValue}));

  /// The returning store's checklist: goods received, the debts notebook.
  Future<CountState> check(int id, {bool? goodsDone, bool? debtsDone}) async {
    final body = await _api.patch('/stock-counts/$id', body: {'goods_done': ?goodsDone, 'debts_done': ?debtsDone});
    return CountState.fromJson(body);
  }

  Future<CountPage> products(int id, {required CountFilter filter, String search = '', int page = 1}) async {
    final body = await _api.get(
      '/stock-counts/$id/products',
      query: {'status': filter.name, if (search.trim().isNotEmpty) 'search': search.trim(), 'page': page},
    );
    final meta = body['meta'] as Map<String, dynamic>? ?? const {};
    return CountPage(
      rows: [for (final row in body['data'] as List? ?? const []) CountRow.fromJson(row as Map<String, dynamic>)],
      page: (meta['current_page'] as num?)?.toInt() ?? page,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? page,
      total: (meta['total'] as num?)?.toInt() ?? 0,
    );
  }

  /// What is on the shelf now for [product], in its unit.
  Future<CountResult> count(int id, Product product, Quantity counted, {required String operationId}) async {
    final body = await _write(operationId, '/stock-counts/$id/lines', {
      'product_id': product.id,
      'counted': counted.format(product.unit),
    });
    return CountResult(
      line: CountLine.fromJson(body['line'] as Map<String, dynamic>),
      product: Product.fromJson(body['product'] as Map<String, dynamic>),
      summary: CountSummary.fromJson(body['summary'] as Map<String, dynamic>? ?? const {}),
    );
  }

  /// Ends the count: the shortage as the gap's sale (less [lossProductIds]) or as a loss.
  Future<CountState> close(
    int id, {
    required CountSettlement settlement,
    Set<int> lossProductIds = const {},
    required String operationId,
  }) async => CountState.fromJson(
    await _write(operationId, '/stock-counts/$id/close', {
      'settlement': settlement.name,
      if (lossProductIds.isNotEmpty) 'loss_product_ids': lossProductIds.toList(),
    }),
  );

  Future<Map<String, dynamic>> _write(String operationId, String path, Map<String, Object?> body) async {
    final key = await _keys.keyFor(operationId);
    try {
      final answer = await _api.post(path, body: body, idempotencyKey: key);
      await _keys.complete(operationId);
      return answer;
    } on ApiFailure catch (failure) {
      if (SaleRepository.isFinalAnswer(failure)) await _keys.complete(operationId);
      rethrow;
    }
  }
}
