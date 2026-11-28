/// `GET /alerts`: what the notifications and the «التنبيهات» screen say. Money parts are null on
/// staff phones (the server leaves them out).
class StoreAlerts {
  const StoreAlerts({
    required this.date,
    required this.stock,
    this.debts,
    this.sales,
    this.suppliers,
    this.subscription,
  });

  factory StoreAlerts.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? map(Object? v) => v is Map<String, dynamic> ? v : null;
    return StoreAlerts(
      date: json['date'] as String? ?? '',
      stock: StockAlert.fromJson(map(json['stock']) ?? const {}),
      debts: map(json['debts']) == null ? null : DebtAlert.fromJson(map(json['debts'])!),
      sales: map(json['sales']) == null ? null : SalesAlert.fromJson(map(json['sales'])!),
      suppliers: map(json['suppliers']) == null ? null : SupplierAlert.fromJson(map(json['suppliers'])!),
      subscription: map(json['subscription']) == null ? null : SubscriptionAlert.fromJson(map(json['subscription'])!),
    );
  }

  /// The store's local date (Y-m-d) when the server answered.
  final String date;
  final StockAlert stock;
  final DebtAlert? debts;
  final SalesAlert? sales;
  final SupplierAlert? suppliers;
  final SubscriptionAlert? subscription;

  /// Owner / manager: debts, sales and suppliers are included.
  bool get withMoney => debts != null;
}

String _money(Object? v) => v is String ? v : (v is num ? v.toStringAsFixed(2) : '0.00');

int _int(Object? v) => v is num ? v.toInt() : 0;

/// A count of debts and what they still owe.
class DebtBucket {
  const DebtBucket({this.count = 0, this.amount = '0.00', this.customers = 0});

  factory DebtBucket.fromJson(Map<String, dynamic>? json) =>
      DebtBucket(count: _int(json?['count']), amount: _money(json?['amount']), customers: _int(json?['customers']));

  final int count;
  final String amount;

  /// Overdue only: how many customers those debts belong to.
  final int customers;
}

class DebtAlert {
  const DebtAlert({
    required this.totalRemaining,
    required this.customers,
    required this.yesterdayAdded,
    required this.yesterdayCollected,
    required this.yesterdayNet,
    required this.dueToday,
    required this.overdue,
  });

  factory DebtAlert.fromJson(Map<String, dynamic> json) {
    final y = json['yesterday'] is Map<String, dynamic> ? json['yesterday'] as Map<String, dynamic> : const {};
    return DebtAlert(
      totalRemaining: _money(json['total_remaining']),
      customers: _int(json['customers']),
      yesterdayAdded: _money(y['added']),
      yesterdayCollected: _money(y['collected']),
      yesterdayNet: _money(y['net']),
      dueToday: DebtBucket.fromJson(json['due_today'] as Map<String, dynamic>?),
      overdue: DebtBucket.fromJson(json['overdue'] as Map<String, dynamic>?),
    );
  }

  final String totalRemaining;
  final int customers;
  final String yesterdayAdded;
  final String yesterdayCollected;

  /// Added − collected − brought back yesterday: how much the debts grew (negative: shrank).
  final String yesterdayNet;
  final DebtBucket dueToday;
  final DebtBucket overdue;
}

class SalesAlert {
  const SalesAlert({
    required this.yesterdayTotal,
    required this.yesterdayCount,
    required this.todayTotal,
    required this.todayCount,
    required this.todayCollected,
    this.todayNetProfit,
  });

  factory SalesAlert.fromJson(Map<String, dynamic> json) {
    final y = json['yesterday'] is Map<String, dynamic> ? json['yesterday'] as Map<String, dynamic> : const {};
    final t = json['today'] is Map<String, dynamic> ? json['today'] as Map<String, dynamic> : const {};
    return SalesAlert(
      yesterdayTotal: _money(y['total']),
      yesterdayCount: _int(y['count']),
      todayTotal: _money(t['total']),
      todayCount: _int(t['count']),
      todayCollected: _money(t['collected']),
      todayNetProfit: t['net_profit'] == null ? null : _money(t['net_profit']),
    );
  }

  final String yesterdayTotal;
  final int yesterdayCount;
  final String todayTotal;
  final int todayCount;
  final String todayCollected;
  final String? todayNetProfit;
}

class LateSupplier {
  const LateSupplier({required this.id, required this.name, required this.balance, required this.days});

  factory LateSupplier.fromJson(Map<String, dynamic> json) => LateSupplier(
    id: _int(json['id']),
    name: json['name'] as String? ?? '',
    balance: _money(json['balance']),
    days: _int(json['days']),
  );

  final int id;
  final String name;
  final String balance;

  /// Days since the oldest delivery its payments have not covered.
  final int days;
}

class SupplierAlert {
  const SupplierAlert({
    required this.owedTotal,
    required this.owingCount,
    required this.lateAfterDays,
    required this.lateCount,
    required this.lateAmount,
    required this.late,
  });

  factory SupplierAlert.fromJson(Map<String, dynamic> json) => SupplierAlert(
    owedTotal: _money(json['owed_total']),
    owingCount: _int(json['owing_count']),
    lateAfterDays: _int(json['late_after_days']),
    lateCount: _int(json['late_count']),
    lateAmount: _money(json['late_amount']),
    late: [
      for (final s in json['late'] as List<dynamic>? ?? const []) LateSupplier.fromJson(s as Map<String, dynamic>),
    ],
  );

  final String owedTotal;
  final int owingCount;
  final int lateAfterDays;
  final int lateCount;
  final String lateAmount;

  /// Longest waiting first (at most 20).
  final List<LateSupplier> late;
}

class StockAlert {
  const StockAlert({this.lowCount = 0, this.outCount = 0, this.lowIds = const [], this.names = const []});

  factory StockAlert.fromJson(Map<String, dynamic> json) => StockAlert(
    lowCount: _int(json['low_count']),
    outCount: _int(json['out_count']),
    lowIds: [for (final id in json['low_ids'] as List<dynamic>? ?? const []) _int(id)],
    names: [
      for (final item in json['items'] as List<dynamic>? ?? const [])
        if (item is Map<String, dynamic>) item['name'] as String? ?? '',
    ],
  );

  final int lowCount;
  final int outCount;
  final List<int> lowIds;

  /// The lowest few, by name.
  final List<String> names;
}

class SubscriptionAlert {
  const SubscriptionAlert({required this.lifecycle, required this.daysLeft});

  factory SubscriptionAlert.fromJson(Map<String, dynamic> json) =>
      SubscriptionAlert(lifecycle: json['lifecycle'] as String? ?? '', daysLeft: _int(json['days_left']));

  /// trial | active | expiring | expired | suspended.
  final String lifecycle;
  final int daysLeft;

  bool get expiring => lifecycle == 'expiring' && daysLeft > 0;
}
