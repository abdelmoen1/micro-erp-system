import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money/fixed_point.dart';

/// «استبدال» (2026-12-19): the item that came back was recorded as a return of its sale, worth
/// [amount] to the customer (whatever went to their debt or credit is already settled there, so
/// this is only what was refunded in cash). The new item is then sold as a normal sale. The till
/// shows the difference so the cashier only takes (or gives back) that: the books stay right
/// because the refund and the new sale are both recorded in full.
class ExchangeCredit {
  const ExchangeCredit({required this.saleId, required this.amount});

  final int saleId;
  final Money amount;

  /// What the customer still pays for [total] (positive), or gets back (negative).
  Money differenceFor(Money total) => total - amount;
}

class ExchangeCreditNotifier extends Notifier<ExchangeCredit?> {
  @override
  ExchangeCredit? build() => null;

  void start(int saleId, Money amount) => state = ExchangeCredit(saleId: saleId, amount: amount);

  void clear() => state = null;
}

final exchangeCreditProvider = NotifierProvider<ExchangeCreditNotifier, ExchangeCredit?>(ExchangeCreditNotifier.new);
