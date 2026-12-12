import '../../../core/money/fixed_point.dart';

/// M-08 header: what the customer owes, from GET /customers/{id}/summary (US-0302).
class CustomerSummary {
  const CustomerSummary({
    required this.remaining,
    required this.overdue,
    required this.openDebts,
    required this.creditLimit,
    this.credit = Money.zero,
    this.local = false,
  });

  factory CustomerSummary.fromJson(Map<String, dynamic> json) => CustomerSummary(
    remaining: Money.parse('${json['remaining'] ?? '0.00'}'),
    credit: Money.parse('${json['credit'] ?? '0.00'}'),
    overdue: Money.parse('${json['overdue'] ?? '0.00'}'),
    openDebts: (json['open_debts_count'] as num?)?.toInt() ?? 0,
    creditLimit: json['credit_limit'] == null ? null : Money.parse('${json['credit_limit']}'),
  );

  final Money remaining;
  final Money overdue;
  final int openDebts;
  final Money? creditLimit;

  /// Paid beyond the debts: the shop holds it for the customer and it pays their next debt.
  final Money credit;

  /// Offline: from the phone's cache, with queued sales and payments applied (R2).
  final bool local;
}

/// One open debt on M-08 (GET /debts?customer_id=…&bucket=open).
class OpenDebt {
  const OpenDebt({
    required this.id,
    required this.invoiceId,
    required this.isOpening,
    required this.remaining,
    required this.dueDate,
    this.originatedOn,
    this.note,
  });

  factory OpenDebt.fromJson(Map<String, dynamic> json) => OpenDebt(
    id: (json['id'] as num).toInt(),
    invoiceId: (json['invoice_id'] as num?)?.toInt(),
    isOpening: json['source'] == 'opening_debt',
    remaining: Money.parse('${json['remaining_amount'] ?? '0.00'}'),
    dueDate: DateTime.tryParse('${json['due_date'] ?? ''}'),
    originatedOn: DateTime.tryParse('${json['originated_on'] ?? ''}'),
    note: (json['note'] as String?)?.trim().isEmpty ?? true ? null : (json['note'] as String).trim(),
  );

  final int id;
  final int? invoiceId;
  final bool isOpening;
  final Money remaining;
  final DateTime? dueDate;

  /// Legacy (opening) debts only: the day the old debt started, and where it came from.
  final DateTime? originatedOn;
  final String? note;

  /// Past its due date by the phone's calendar (the store and its phones share one timezone).
  bool isOverdue(DateTime today) {
    final due = dueDate;
    return due != null && remaining.isPositive && due.isBefore(DateTime(today.year, today.month, today.day));
  }
}

/// One payment operation on M-08 (a pay-all group is one row).
class PaymentRow {
  const PaymentRow({
    required this.amount,
    required this.paidAt,
    required this.by,
    required this.method,
    required this.reversed,
  });

  factory PaymentRow.fromJson(Map<String, dynamic> json) => PaymentRow(
    amount: Money.parse('${json['total_amount'] ?? '0.00'}'),
    paidAt: DateTime.tryParse('${json['paid_at'] ?? ''}')?.toLocal(),
    by: json['created_by'] as String?,
    method: json['method'] as String? ?? 'cash',
    reversed: json['is_reversed'] == true,
  );

  final Money amount;
  final DateTime? paidAt;
  final String? by;
  final String method;
  final bool reversed;
}

/// The server's answer to a payment: what was paid and what is left (US-0705).
class PaymentReceipt {
  const PaymentReceipt({
    required this.paid,
    required this.remainingAfter,
    this.creditAdded = Money.zero,
    this.creditAfter = Money.zero,
    this.localRef,
  });

  final Money paid;
  final Money remainingAfter;

  /// The part paid beyond what was owed, kept as the customer's credit, and their credit now.
  final Money creditAdded;
  final Money creditAfter;

  /// Saved on the phone and waiting for the sync (R2); the server has not seen it yet.
  final String? localRef;

  bool get pending => localRef != null;
}
