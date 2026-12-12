import 'dart:convert';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_failure.dart';
import '../../../core/api/idempotency_key_store.dart';
import '../../../core/storage/key_value_store.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/offline/offline_store.dart';
import '../../returns/domain/returns.dart';
import '../domain/cart.dart';

/// The body of POST /sales (docs/api/sales.http). Built from the cart; no prices are sent.
class SaleDraft {
  const SaleDraft({
    required this.cart,
    required this.paidAmount,
    this.discount = Money.zero,
    this.customerId,
    this.paymentMethod,
    this.receivingAccountId,
    this.dueDate,
    this.notes,
    this.confirmOverLimit = false,
  });

  /// The store's account a transfer went to (required at the till for a transfer).
  final int? receivingAccountId;

  final Cart cart;
  final Money paidAmount;

  /// Taken off the lines' sum at the till; sent only when there is one.
  final Money discount;

  /// What the customer owes: the lines' sum less [discount].
  Money get total => cart.total - discount;

  /// Required by the server when [paidAmount] is below the total (D-07).
  final int? customerId;

  /// `cash`, `jawwal_pay`, `palpay` or `bank_of_palestine`; required when [paidAmount] > 0.
  final String? paymentMethod;

  /// `YYYY-MM-DD`, only when a debt results.
  final String? dueDate;
  final String? notes;

  /// Owner / Manager only, after they confirmed the credit-limit warning (D-26).
  final bool confirmOverLimit;

  Money get debtPreview => total > paidAmount ? total - paidAmount : Money.zero;

  Map<String, Object?> toJson() => {
    'customer_id': ?customerId,
    'items': cart.toSaleItems(),
    if (discount.isPositive) 'discount_amount': discount.toApi(),
    'paid_amount': paidAmount.toApi(),
    'payment_method': ?paymentMethod,
    'receiving_account_id': ?receivingAccountId,
    'due_date': ?dueDate,
    'notes': ?notes,
    if (confirmOverLimit) 'confirm_over_limit': true,
  };
}

/// A product the sale took below zero (D-27). Shown as a notice; it never blocks the sale.
class NegativeStockWarning {
  const NegativeStockWarning({required this.productId, required this.name, required this.balanceAfter});

  final int productId;
  final String name;

  /// In the product's unit, e.g. `"-3"` or `"-0.250"`.
  final String balanceAfter;
}

/// One printed line of a sale (snapshots taken by the server at the sale).
class SaleLine {
  const SaleLine({
    required this.name,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    this.packSize,
    this.id = 0,
    this.productId,
    this.returned = Quantity.zero,
  });

  factory SaleLine.fromJson(Map<String, dynamic> json) => SaleLine(
    name: json['item_name'] as String? ?? '',
    unit: ProductUnit.fromApi(json['unit']),
    quantity: Quantity.parse(json['quantity'] ?? '0'),
    unitPrice: Money.parse(json['unit_price'] as String? ?? '0.00'),
    lineTotal: Money.parse((json['line_total'] ?? json['total']) as String? ?? '0.00'),
    packSize: (json['pack_size'] as num?)?.toInt(),
    id: (json['id'] as num?)?.toInt() ?? 0,
    productId: (json['product_id'] as num?)?.toInt(),
    returned: Quantity.parse(json['returned_quantity'] ?? '0'),
  );

  final int id;
  final int? productId;

  /// Already returned, in this line's own unit.
  final Quantity returned;
  final String name;
  final ProductUnit unit;
  final Quantity quantity;
  final Money unitPrice;
  final Money lineTotal;

  /// Sold by the carton: [quantity] and [unitPrice] are per carton of [packSize] pieces.
  final int? packSize;

  bool get isPack => packSize != null;

  Quantity get returnable => quantity - returned;

  /// The pieces behind a carton line (or the quantity itself).
  Quantity get baseQuantity => isPack ? Quantity.milli(quantity.milli * packSize!) : quantity;
}

/// A recorded sale as the receipt (M-06) shows it: number, lines, totals, debt, who sold it, and
/// the server's NEGATIVE_STOCK warnings (D-27). Also the result of a void.
class SaleReceipt {
  const SaleReceipt({
    required this.id,
    required this.total,
    required this.paid,
    required this.debt,
    required this.flags,
    required this.warnings,
    this.discount = Money.zero,
    this.status = 'active',
    this.lines = const [],
    this.paymentMethod,
    this.customerName,
    this.customerPhone,
    this.sellerName,
    this.createdAt,
    this.dueDate,
    this.voidedAt,
    this.voidedByName,
    this.voidReason,
    this.returned,
    this.localRef,
    this.openDebt = Money.zero,
    this.creditPaid = Money.zero,
    this.returns = const [],
  });

  factory SaleReceipt.fromJson(Map<String, dynamic> body) {
    final data = body['data'] as Map<String, dynamic>;
    final customer = data['customer'] is Map<String, dynamic> ? data['customer'] as Map<String, dynamic> : null;
    final seller = data['seller'] is Map<String, dynamic> ? data['seller'] as Map<String, dynamic> : null;
    final debt = data['debt'] is Map<String, dynamic> ? data['debt'] as Map<String, dynamic> : null;
    return SaleReceipt(
      id: (data['id'] as num).toInt(),
      status: data['status'] as String? ?? 'active',
      total: Money.parse(data['total_amount'] as String),
      // Older servers send no discount: the total is then the lines' sum.
      discount: Money.parse(data['discount_amount'] as String? ?? '0.00'),
      paid: Money.parse(data['paid_amount'] as String),
      debt: Money.parse(data['debt_amount'] as String? ?? '0.00'),
      paymentMethod: data['payment_method'] as String?,
      lines: [
        for (final l in data['items'] as List<dynamic>? ?? const []) SaleLine.fromJson(l as Map<String, dynamic>),
      ],
      customerName: customer?['name'] as String?,
      customerPhone: customer?['phone'] as String?,
      sellerName: seller?['name'] as String?,
      createdAt: DateTime.tryParse(data['created_at'] as String? ?? '')?.toLocal(),
      dueDate: debt?['due_date'] as String?,
      voidedAt: DateTime.tryParse(data['voided_at'] as String? ?? '')?.toLocal(),
      voidedByName: data['voided_by_name'] as String?,
      voidReason: data['void_reason'] as String?,
      returned: data['returned_amount'] is String ? Money.parse(data['returned_amount'] as String) : null,
      openDebt: debt != null && debt['status'] != 'cancelled' ? Money.parse('${debt['remaining_amount'] ?? '0.00'}') : Money.zero,
      creditPaid: debt != null && debt['status'] != 'cancelled' ? Money.parse('${debt['credit_paid'] ?? '0.00'}') : Money.zero,
      returns: [
        for (final row in data['returns'] as List<dynamic>? ?? const []) SaleReturnRecord.fromJson(row as Map<String, dynamic>),
      ],
      flags: [for (final f in body['flags'] as List<dynamic>? ?? const []) f as String],
      warnings: [
        for (final w in body['warnings'] as List<dynamic>? ?? const [])
          if ((w as Map<String, dynamic>)['code'] == 'NEGATIVE_STOCK')
            NegativeStockWarning(
              productId: (w['product_id'] as num).toInt(),
              name: w['name'] as String? ?? '',
              balanceAfter: w['balance_after'] as String? ?? '',
            ),
      ],
    );
  }

  final int id;
  final String status;

  /// What the customer owes, after [discount].
  final Money total;

  /// Taken off the lines' sum at the till.
  final Money discount;
  final Money paid;
  final Money debt;
  final List<String> flags;
  final List<NegativeStockWarning> warnings;
  final List<SaleLine> lines;

  /// `cash`, `jawwal_pay`, `palpay`, `bank_of_palestine`, or null when nothing was paid.
  final String? paymentMethod;
  final String? customerName;
  final String? customerPhone;
  final String? sellerName;
  final DateTime? createdAt;

  /// `YYYY-MM-DD` of the debt, when one was set.
  final String? dueDate;
  final DateTime? voidedAt;
  final String? voidedByName;
  final String? voidReason;

  /// Value of the goods returned against this sale (GET /sales/{id} only; null elsewhere).
  final Money? returned;

  /// What is still owed on this sale now; a return lowers it before any cash goes back.
  final Money openDebt;

  /// What the customer's credit paid on this sale; a return gives it back to the credit before cash.
  final Money creditPaid;
  final List<SaleReturnRecord> returns;

  /// R2: saved on the phone, waiting for the sync. There is no server number (and no void) yet.
  final String? localRef;

  bool get isPending => localRef != null;

  /// The lines' sum before the discount.
  Money get subtotal => total + discount;

  /// What [lines] worth of this sale were charged: less their share of the discount, half-up like
  /// the server, which computes the return's final figure.
  Money charged(Money lines) {
    if (!discount.isPositive || !subtotal.isPositive) return lines;
    final share = (discount.cents * lines.cents * 2 + subtotal.cents) ~/ (subtotal.cents * 2);
    return Money.cents(lines.cents - share);
  }

  bool get isVoided => status == 'voided';

  /// Keeps the server's warnings from the sale itself when a void response (which has none) replaces it.
  SaleReceipt withWarningsFrom(SaleReceipt sale) => SaleReceipt(
    id: id,
    status: status,
    total: total,
    discount: discount,
    paid: paid,
    debt: debt,
    flags: sale.flags,
    warnings: sale.warnings,
    lines: lines,
    paymentMethod: paymentMethod,
    customerName: customerName,
    customerPhone: customerPhone,
    sellerName: sellerName,
    createdAt: createdAt,
    dueDate: dueDate ?? sale.dueDate,
    voidedAt: voidedAt,
    voidedByName: voidedByName,
    voidReason: voidReason,
    returned: returned,
  );
}

/// One page of sales, newest first.
class SalesPage {
  const SalesPage({required this.sales, required this.hasMore});

  final List<SaleReceipt> sales;
  final bool hasMore;
}

/// POST /sales with a persisted Idempotency-Key (US-0506 AC3, 05 §4.1).
///
/// [operationId] names one checkout. Its key survives timeouts and app restarts, so retrying the
/// same checkout can never record two sales. The key is released only when the server has given a
/// final answer. A changed request (e.g. the confirmed credit-limit override) is a NEW operation.
class SaleRepository {
  SaleRepository(this._api, this._keys, [this._cache]);

  final ApiClient _api;
  final IdempotencyKeyStore _keys;

  /// Phone storage for the last receiving accounts (offline transfer sales).
  final KeyValueStore? _cache;

  /// GET /sales: the store's sales (voided ones too, marked), newest first, 20 a page. [from] and
  /// [to] are store days `YYYY-MM-DD`; the server reads them in the store's timezone.
  /// [type] and [activeOnly] narrow it to what a dashboard figure counts.
  Future<SalesPage> history({String? from, String? to, int page = 1, String? type, bool activeOnly = false}) async {
    final body = await _api.get(
      '/sales',
      query: {
        'source': 'sale',
        'status': activeOnly ? 'active' : 'all',
        'per_page': 20,
        'page': page,
        'from': ?from,
        'to': ?to,
        'type': ?type,
      },
    );
    final meta = body['meta'] is Map<String, dynamic> ? body['meta'] as Map<String, dynamic> : const {};
    return SalesPage(
      sales: [
        for (final row in body['data'] as List<dynamic>? ?? const [])
          SaleReceipt.fromJson({'data': row as Map<String, dynamic>}),
      ],
      hasMore: ((meta['current_page'] as num?) ?? 1) < ((meta['last_page'] as num?) ?? 1),
    );
  }

  Future<RegisterPage<SaleReturnRecord>> saleReturns({String? from, String? to, int page = 1}) async {
    final body = await _api.get('/returns/sales', query: {'per_page': 20, 'page': page, 'from': ?from, 'to': ?to});
    return RegisterPage.fromBody(body, SaleReturnRecord.fromJson);
  }

  /// POST /sales/{id}/returns (US-0601). The operation follows the body, so a retry of the same
  /// return is one return, and an edited one is new.
  Future<SaleReturnRecord> returnSale(int saleId, {required List<ReturnChoice> lines, required String reason}) async {
    final body = {
      'items': [
        for (final line in lines)
          {'invoice_item_id': line.id, 'quantity': line.quantity.toString(), 'damaged': line.flagged},
      ],
      'reason': reason,
    };
    final operationId = 'sale-return-$saleId-${stableHash(jsonEncode(body))}';
    final key = await _keys.keyFor(operationId);
    try {
      final answer = await _api.post('/sales/$saleId/returns', body: body, idempotencyKey: key);
      await _keys.complete(operationId);
      return SaleReturnRecord.fromJson(answer['data'] as Map<String, dynamic>);
    } on ApiFailure catch (failure) {
      if (isFinalAnswer(failure)) await _keys.complete(operationId);
      rethrow;
    }
  }

  /// GET /sales/{id}: one sale with its lines, payment, debt, void and returns.
  Future<SaleReceipt> sale(int saleId) async => SaleReceipt.fromJson(await _api.get('/sales/$saleId'));

  Future<SaleReceipt> submit(SaleDraft draft, {required String operationId}) async {
    final key = await _keys.keyFor(operationId);
    try {
      final body = await _api.post('/sales', body: draft.toJson(), idempotencyKey: key);
      await _keys.complete(operationId);
      return SaleReceipt.fromJson(body);
    } on ApiFailure catch (failure) {
      if (isFinalAnswer(failure)) await _keys.complete(operationId);
      rethrow;
    }
  }

  /// The store's active accounts for [provider]. The last answer is kept on the phone, so a
  /// transfer sale can still name its (required) account without internet.
  Future<List<Map<String, dynamic>>> receivingAccounts(String provider) async {
    final key = 'receiving_accounts.$provider';
    try {
      final body = await _api.get('/receiving-accounts', query: {'provider': provider});
      final rows = [for (final row in body['data'] as List<dynamic>? ?? const []) Map<String, dynamic>.from(row as Map)];
      try {
        await _cache?.write(key, jsonEncode(rows));
      } on Object {
        // Not kept: the next offline sale asks the server again.
      }
      return rows;
    } on NetworkFailure {
      final saved = await _cache?.read(key);
      if (saved == null || saved.isEmpty) rethrow;
      return [for (final row in jsonDecode(saved) as List<dynamic>) Map<String, dynamic>.from(row as Map)];
    }
  }

  /// US-1103 offline sale: committed on the phone in one transaction (the queued request and the
  /// stock and balance it moves), with this checkout's Idempotency-Key as its
  /// `client_transaction_id`. The payload is exactly the online body, so a checkout whose online
  /// attempt timed out is still recorded once. The prices charged travel with it (decision A).
  /// Throws [QueueFull] at the queue limit (BR-12); the key is then kept for the retry.
  Future<SaleReceipt> queue(
    SaleDraft draft, {
    required String operationId,
    required OfflineStore local,
    required int? userId,
    String? customerName,
    String? customerPhone,
    String? sellerName,
  }) async {
    final key = await _keys.keyFor(operationId);
    final cart = draft.cart;
    final debt = draft.debtPreview;
    final item = await local.enqueue(
      clientTransactionId: key,
      userId: userId,
      type: 'sale',
      payload: draft.toJson(),
      charged: [
        for (final line in cart.lines)
          {'product_id': line.product.id, 'sale_unit': line.pack ? 'pack' : null, 'unit_price': line.unitPrice.toApi()},
      ],
      summary: {
        'total': draft.total.toApi(),
        if (draft.discount.isPositive) 'discount': draft.discount.toApi(),
        'paid': draft.paidAmount.toApi(),
        'debt': debt.toApi(),
        'method': draft.paymentMethod,
        'customer_name': customerName,
        'lines': cart.lines.length,
      },
      effects: [
        for (final line in cart.lines) OutboxEffect.stock(line.product.id, Quantity.milli(-line.baseQuantity.milli)),
        if (debt.isPositive && draft.customerId != null) OutboxEffect.balance(draft.customerId!, debt),
      ],
    );
    await _keys.complete(operationId);

    return SaleReceipt(
      id: 0,
      localRef: item.localRef,
      total: draft.total,
      discount: draft.discount,
      paid: draft.paidAmount,
      debt: debt,
      flags: const [],
      warnings: const [],
      lines: [
        for (final line in cart.lines)
          SaleLine(
            name: line.product.name,
            unit: line.product.unit,
            quantity: line.quantity,
            unitPrice: line.unitPrice,
            lineTotal: line.total,
            packSize: line.pack ? line.product.packSize : null,
          ),
      ],
      paymentMethod: draft.paidAmount.isPositive ? draft.paymentMethod : null,
      customerName: customerName,
      customerPhone: customerPhone,
      sellerName: sellerName,
      createdAt: item.occurredAt,
      dueDate: draft.dueDate,
    );
  }

  /// POST /sales/{id}/void (US-0503, owner / manager). Same key discipline as [submit]: one key per
  /// sale, kept until a final answer, so a retried void never reverses stock twice.
  Future<SaleReceipt> voidSale(int saleId, {required String reason}) async {
    // The reason is part of the body, so an edited reason is a new operation (a reused key with a
    // different body is a 409). A second void of an already voided sale is refused by the server.
    final operationId = 'void-$saleId-${stableHash(reason.trim())}';
    final key = await _keys.keyFor(operationId);
    try {
      final body = await _api.post('/sales/$saleId/void', body: {'reason': reason.trim()}, idempotencyKey: key);
      await _keys.complete(operationId);
      return SaleReceipt.fromJson(body);
    } on ApiFailure catch (failure) {
      if (isFinalAnswer(failure)) await _keys.complete(operationId);
      rethrow;
    }
  }

  /// POST /returns/sales/{id}/void (owner / manager): cancels a return made by mistake. The server
  /// takes the goods off the shelf again and puts the amount back on the debt, once; same key
  /// discipline as [voidSale], so a retry never reverses twice.
  Future<SaleReturnRecord> voidSaleReturn(int returnId, {required String reason}) async {
    final operationId = 'void-sale-return-$returnId-${stableHash(reason.trim())}';
    final key = await _keys.keyFor(operationId);
    try {
      final body = await _api.post('/returns/sales/$returnId/void', body: {'reason': reason.trim()}, idempotencyKey: key);
      await _keys.complete(operationId);
      return SaleReturnRecord.fromJson(body['data'] as Map<String, dynamic>);
    } on ApiFailure catch (failure) {
      if (isFinalAnswer(failure)) await _keys.complete(operationId);
      rethrow;
    }
  }

  /// Same value across app restarts (unlike [String.hashCode]).
  static String stableHash(String text) => IdempotencyKeyStore.stableHash(text);

  /// The server decided, so the same request must not be resent with this key. Unknown outcomes
  /// (no response, 5xx, throttling, an expired session the user will renew) keep the key.
  static bool isFinalAnswer(ApiFailure failure) => switch (failure) {
    NetworkFailure() || ServerError() || TooManyRequests() || Unauthenticated() => false,
    _ => true,
  };
}
