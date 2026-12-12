import 'package:intl/intl.dart' show DateFormat;

import '../../../core/api/api_client.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/offline/offline_fallback.dart';
import '../../../core/offline/offline_store.dart';
import '../domain/customer.dart';
import '../domain/ledger.dart';
import '../domain/statement_link.dart';

/// The customer endpoints of the sale flow (M-05 picker, quick-create) and of the customer tab
/// (M-07 list, M-08 detail, M-09 payment).
class CustomerRepository {
  CustomerRepository(this._api, {OfflineReads? offline}) : _offline = offline ?? OfflineReads(null, () => true);

  final ApiClient _api;

  /// R2: the local customer cache when the server cannot be reached (US-1102).
  final OfflineReads _offline;

  /// By name or phone; an empty [query] lists the newest customers. Each row carries its balance.
  /// The POS picker sees active customers only (US-0301 AC4); the customer tab passes [all], since
  /// an inactive customer stays payable.
  Future<List<Customer>> search(String query, {bool all = false}) async {
    final q = query.trim();
    return _offline.read(() async {
      final body = await _api.get(
        '/customers',
        query: {'per_page': 30, if (q.isNotEmpty) 'search': q, if (all) 'status': 'all'},
      );
      final data = body['data'] as List<dynamic>? ?? const [];
      return [for (final row in data) Customer.fromJson(row as Map<String, dynamic>)];
    }, (local) => local.searchCustomers(q, all: all));
  }

  /// POST /customers with the name and phone only; the credit limit is set later by an owner.
  /// Validation failures (e.g. a phone already used) are thrown as `ValidationFailed`.
  Future<Customer> create({required String name, required String phone}) async {
    final body = await _api.post('/customers', body: {'name': name.trim(), 'phone': phone.trim()});
    final json = (body['customer'] ?? body['data']) as Map<String, dynamic>;
    return Customer.fromJson({...json, 'balance': json['balance'] ?? '0.00'});
  }

  /// Offline: the cached balance with the queued sales and payments applied ([CustomerSummary.local]).
  Future<CustomerSummary> summary(int customerId) async {
    return _offline.read(() async {
      final body = await _api.get('/customers/$customerId/summary');
      return CustomerSummary.fromJson(body['data'] as Map<String, dynamic>? ?? const {});
    }, (local) async {
      final customer = await local.customer(customerId);
      return CustomerSummary(
        remaining: customer?.balance ?? Money.zero,
        credit: customer?.credit ?? Money.zero,
        overdue: customer?.overdue ?? Money.zero,
        openDebts: 0,
        creditLimit: customer?.creditLimit,
        local: true,
      );
    });
  }

  /// Open debts, oldest due first (the order a payment pays them). Offline: none are listed.
  Future<List<OpenDebt>> openDebts(int customerId) async {
    return _offline.read(() async {
      final body = await _api.get(
        '/debts',
        query: {'customer_id': customerId, 'bucket': 'open', 'sort': 'due', 'per_page': 50},
      );
      final data = body['data'] as List<dynamic>? ?? const [];
      return [for (final row in data) OpenDebt.fromJson(row as Map<String, dynamic>)];
    }, (_) async => const []);
  }

  Future<List<PaymentRow>> payments(int customerId) async {
    return _offline.read(() async {
      final body = await _api.get('/payments', query: {'customer_id': customerId, 'per_page': 10});
      final data = body['data'] as List<dynamic>? ?? const [];
      return [for (final row in data) PaymentRow.fromJson(row as Map<String, dynamic>)];
    }, (_) async => const []);
  }

  /// Today's debt repayments, newest first (the server reads the day in the store's timezone).
  Future<List<CollectedPayment>> collectedToday() async {
    final day = DateFormat('yyyy-MM-dd', 'en').format(DateTime.now());
    final body = await _api.get('/payments', query: {'from': day, 'to': day, 'per_page': 50});
    final data = body['data'] as List<dynamic>? ?? const [];
    return [for (final row in data) CollectedPayment.fromJson(row as Map<String, dynamic>)];
  }

  /// The customer's statement link for WhatsApp: the same link every time, created on first use.
  /// [renew] (owner / manager) replaces it, and the link sent before stops opening.
  Future<StatementLink> statementLink(int customerId, {bool renew = false}) async {
    final body = await _api.post('/customers/$customerId/statement-link', body: {if (renew) 'renew': true});
    return StatementLink.fromJson(body['data'] as Map<String, dynamic>? ?? const {});
  }

  /// Stops the link (owner / manager): the customer can no longer open the statement from it.
  Future<void> stopStatementLink(int customerId) => _api.delete('/customers/$customerId/statement-link');

  Future<List<Debtor>> debtors() async {
    final body = await _api.get('/debts/balances');
    final data = body['data'] as List<dynamic>? ?? const [];
    return [for (final row in data) Debtor.fromJson(row as Map<String, dynamic>)];
  }

  /// POST /debts: an old debt from before Hisbah (owner or manager). It is an obligation only; the
  /// server records no sale, stock movement or payment. The same [idempotencyKey] on a retry can
  /// never record it twice. Returns the new debt's remaining amount.
  Future<Money> recordLegacyDebt({
    required int customerId,
    required Money amount,
    required String idempotencyKey,
    String? originatedOn,
    String? dueDate,
    String? note,
  }) async {
    final body = await _api.post(
      '/debts',
      body: {
        'customer_id': customerId,
        'amount': amount.toApi(),
        'originated_on': ?originatedOn,
        'due_date': ?dueDate,
        'note': ?note,
      },
      idempotencyKey: idempotencyKey,
    );
    final debt = (body['data'] as Map<String, dynamic>? ?? const {})['debt'] as Map<String, dynamic>? ?? const {};
    return Money.parse('${debt['remaining_amount'] ?? amount.toApi()}');
  }

  /// US-0705: the whole balance when [amount] is null, else that amount to the oldest debts first;
  /// what exceeds the debts stays with the shop as the customer's credit. [credit] is that extra as
  /// the cashier saw the balance; the offline sync accepts no more extra than it.
  /// The same [idempotencyKey] on a retry can never record the payment twice (AC3).
  Future<PaymentReceipt> pay({
    required int customerId,
    required String method,
    required String idempotencyKey,
    Money? amount,
    int? receivingAccountId,
    Money? credit,
  }) async {
    final body = await _api.post(
      '/customers/$customerId/debts/pay-all',
      body: {
        'method': method,
        'amount': ?amount?.toApi(),
        'receiving_account_id': ?receivingAccountId,
        'credit': ?credit?.toApi(),
      },
      idempotencyKey: idempotencyKey,
    );
    final data = body['data'] as Map<String, dynamic>? ?? const {};
    return PaymentReceipt(
      paid: Money.parse('${data['total_paid'] ?? '0.00'}'),
      remainingAfter: Money.parse('${data['remaining_after'] ?? '0.00'}'),
      creditAdded: Money.parse('${data['credit_added'] ?? '0.00'}'),
      creditAfter: Money.parse('${data['credit_after'] ?? '0.00'}'),
    );
  }

  /// US-1103 offline payment: committed on the phone with its [idempotencyKey] as the
  /// `client_transaction_id`, and the customer's shown balance lowered at once. [body] is exactly
  /// what [pay] would have sent, so a payment whose online attempt may have arrived is still
  /// recorded once. Throws [QueueFull] at the queue limit (BR-12).
  Future<PaymentReceipt> queuePayment({
    required OfflineStore local,
    required Customer customer,
    required int? userId,
    required String method,
    required String idempotencyKey,
    required Money amount,
    required Money remainingBefore,
    Money creditBefore = Money.zero,
    bool sendAmount = true,
    int? receivingAccountId,
    Money? credit,
  }) async {
    final item = await local.enqueue(
      clientTransactionId: idempotencyKey,
      userId: userId,
      type: 'payment',
      payload: {
        'customer_id': customer.id,
        'method': method,
        if (sendAmount) 'amount': amount.toApi(),
        'receiving_account_id': ?receivingAccountId,
        // Same body as [pay]: the extra meant as credit, so the sync can tell it from a stale balance.
        if (sendAmount) 'credit': ?credit?.toApi(),
      },
      summary: {'amount': amount.toApi(), 'method': method, 'customer_name': customer.name},
      effects: [OutboxEffect.balance(customer.id, Money.cents(-amount.cents))],
    );
    final net = remainingBefore - creditBefore - amount;
    return PaymentReceipt(
      paid: amount,
      remainingAfter: net.isPositive ? net : Money.zero,
      creditAdded: amount > remainingBefore ? amount - remainingBefore : Money.zero,
      creditAfter: net.isNegative ? Money.cents(-net.cents) : Money.zero,
      localRef: item.localRef,
    );
  }
}
