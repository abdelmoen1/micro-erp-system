import '../../../core/money/fixed_point.dart';

/// The periods an account's figures are shown for, as the API names them.
const accountPeriods = ['today', 'this_week', 'this_month'];

Money _money(Object? value) => Money.parse('${value ?? '0'}');

/// What came in and went out of an account in one period.
class AccountFlow {
  const AccountFlow({required this.moneyIn, required this.moneyOut});

  factory AccountFlow.fromJson(Map<String, dynamic>? json) =>
      AccountFlow(moneyIn: _money(json?['in']), moneyOut: _money(json?['out']));

  static const zero = AccountFlow(moneyIn: Money.zero, moneyOut: Money.zero);

  final Money moneyIn;
  final Money moneyOut;
}

/// A transfer account (PalPay, Jawwal Pay, Bank of Palestine) as a ledger: what it started with,
/// what came in from sales and repayments, what went out to suppliers, and what is in it now.
class AccountSummary {
  const AccountSummary({
    required this.id,
    required this.provider,
    required this.name,
    required this.identifier,
    required this.openingBalance,
    required this.balance,
    required this.periods,
  });

  factory AccountSummary.fromJson(Map<String, dynamic> json) {
    final periods = json['periods'] is Map ? Map<String, dynamic>.from(json['periods'] as Map) : const <String, dynamic>{};
    return AccountSummary(
      id: (json['id'] as num).toInt(),
      provider: json['provider'] as String? ?? '',
      name: json['account_name'] as String? ?? '',
      identifier: json['account_identifier'] as String? ?? '',
      openingBalance: _money(json['opening_balance']),
      balance: _money(json['balance']),
      periods: {
        for (final key in accountPeriods)
          key: AccountFlow.fromJson(periods[key] is Map ? Map<String, dynamic>.from(periods[key] as Map) : null),
      },
    );
  }

  final int id;
  final String provider;
  final String name;
  final String identifier;
  final Money openingBalance;
  final Money balance;
  final Map<String, AccountFlow> periods;

  AccountFlow flow(String period) => periods[period] ?? AccountFlow.zero;
}

/// One line on an account: a sale or a repayment in, a supplier payment out.
class AccountMovement {
  const AccountMovement({
    required this.kind,
    required this.id,
    required this.at,
    required this.amount,
    required this.isIn,
    this.name,
    this.supplierId,
  });

  factory AccountMovement.fromJson(Map<String, dynamic> json) => AccountMovement(
    kind: json['kind'] as String? ?? '',
    id: (json['id'] as num?)?.toInt() ?? 0,
    at: DateTime.tryParse(json['at'] as String? ?? '')?.toLocal() ?? DateTime.now(),
    amount: _money(json['amount']),
    isIn: json['direction'] != 'out',
    name: json['name'] as String?,
    supplierId: (json['supplier_id'] as num?)?.toInt(),
  );

  /// `sale`, `repayment` or `supplier_payment`.
  final String kind;
  final int id;
  final DateTime at;
  final Money amount;
  final bool isIn;

  /// The customer, or the supplier paid.
  final String? name;
  final int? supplierId;
}

class AccountMovements {
  const AccountMovements({required this.account, required this.moneyIn, required this.moneyOut, required this.movements});

  factory AccountMovements.fromJson(Map<String, dynamic> json) => AccountMovements(
    account: AccountSummary.fromJson(Map<String, dynamic>.from(json['account'] as Map)),
    moneyIn: _money(json['in']),
    moneyOut: _money(json['out']),
    movements: [
      for (final row in json['movements'] as List<dynamic>? ?? const [])
        AccountMovement.fromJson(Map<String, dynamic>.from(row as Map)),
    ],
  );

  final AccountSummary account;
  final Money moneyIn;
  final Money moneyOut;
  final List<AccountMovement> movements;
}
