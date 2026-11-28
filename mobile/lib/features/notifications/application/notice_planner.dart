import 'dart:convert';

import '../../../core/widgets/ltr_value.dart' show formatShekel;
import '../../../l10n/app_localizations.dart';
import '../domain/notice_prefs.dart';
import '../domain/store_alerts.dart';

/// One notification to show now.
class PlannedNotice {
  const PlannedNotice(this.kind, this.title, this.lines);

  final NoticeKind kind;
  final String title;
  final List<String> lines;

  String get body => lines.join('\n');
}

/// What this phone already told the user, so each notice comes once (per day, per week per
/// supplier, per newly-low product, every few hours for unsent sales). Kept per signed-in user.
class NoticeMemory {
  NoticeMemory({Map<String, String>? days, Set<int>? lowIds, Map<int, String>? suppliers, this.unsyncedAt})
    : days = days ?? {},
      lowIds = lowIds ?? {},
      suppliers = suppliers ?? {};

  factory NoticeMemory.decode(String? raw) {
    if (raw == null || raw.isEmpty) return NoticeMemory();
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return NoticeMemory(
        days: {for (final e in (json['days'] as Map<String, dynamic>? ?? const {}).entries) e.key: '${e.value}'},
        lowIds: {for (final id in json['low_ids'] as List<dynamic>? ?? const []) (id as num).toInt()},
        suppliers: {
          for (final e in (json['suppliers'] as Map<String, dynamic>? ?? const {}).entries)
            ?int.tryParse(e.key): '${e.value}',
        },
        unsyncedAt: DateTime.tryParse(json['unsynced_at'] as String? ?? ''),
      );
    } on Object {
      return NoticeMemory();
    }
  }

  static String storageKey(int userId) => 'notices.memory.$userId';

  /// Slot or kind → the local date (Y-m-d) it was last handled.
  final Map<String, String> days;

  /// The products that were under their minimum at the last morning check.
  Set<int> lowIds;

  /// Supplier id → the date it was last reminded about.
  final Map<int, String> suppliers;
  DateTime? unsyncedAt;

  String encode() => jsonEncode({
    'days': days,
    'low_ids': lowIds.toList()..sort(),
    'suppliers': {for (final e in suppliers.entries) '${e.key}': e.value},
    'unsynced_at': unsyncedAt?.toIso8601String(),
  });
}

/// What the phone knows without the server.
class LocalFacts {
  const LocalFacts({this.pending = 0, this.oldestPendingAt, this.heldCarts = 0});

  final int pending;
  final DateTime? oldestPendingAt;
  final int heldCarts;
}

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Decides, from the clock, the user's choices and what was already shown, which notifications are
/// due now. Pure: the runner fetches, shows and saves.
class NoticePlanner {
  NoticePlanner({
    required this.t,
    required this.prefs,
    required this.memory,
    required this.now,
    required this.withMoney,
  });

  /// The morning notices wait for the server until this long after the chosen time; later than
  /// that the morning is skipped rather than sent in the afternoon.
  static const morningWindow = Duration(hours: 6);

  /// Unsent sales are mentioned once they are this old, and again after [unsyncedRepeat].
  static const unsyncedAfter = Duration(hours: 3);
  static const unsyncedRepeat = Duration(hours: 6);

  /// A supplier still owed is reminded about again a week after the last reminder.
  static const supplierRepeatDays = 7;

  final AppLocalizations t;
  final NoticePrefs prefs;
  final NoticeMemory memory;
  final DateTime now;

  /// Owner / manager (money notices); staff get stock, unsent sales and held carts only.
  final bool withMoney;

  String get _today => dateKey(now);

  DateTime _at(int minutes) => DateTime(now.year, now.month, now.day, minutes ~/ 60, minutes % 60);

  bool _on(NoticeKind k) => prefs.isOn(k) && (withMoney || !k.money);

  bool _slotOn(NoticeSlot slot) => NoticeKind.values.any((k) => k.slot == slot && _on(k));

  /// The morning notices are due and not handled today (they need the server's numbers).
  bool get morningDue {
    final start = _at(prefs.morningMinutes);
    return _slotOn(NoticeSlot.morning) &&
        memory.days['morning'] != _today &&
        !now.isBefore(start) &&
        now.isBefore(start.add(morningWindow));
  }

  /// Too late for this morning's notices: they are marked handled without being shown.
  bool get morningMissed {
    final start = _at(prefs.morningMinutes);
    return memory.days['morning'] != _today && !now.isBefore(start.add(morningWindow));
  }

  bool get _eveningStarted => !now.isBefore(_at(prefs.eveningMinutes));

  /// Today's summary is due (it needs the server's numbers).
  bool get eveningSummaryDue => _on(NoticeKind.evening) && _eveningStarted && memory.days['evening'] != _today;

  bool get heldCartsDue => _on(NoticeKind.heldCarts) && _eveningStarted && memory.days['heldCarts'] != _today;

  bool get needsServer => morningDue || eveningSummaryDue;

  /// The morning notices from the server's numbers; marks the morning handled.
  List<PlannedNotice> morning(StoreAlerts alerts) {
    memory.days['morning'] = _today;
    return [
      if (_on(NoticeKind.morning)) ?_morningSummary(alerts),
      if (_on(NoticeKind.debtsDue)) ?_debtsDue(alerts.debts),
      if (_on(NoticeKind.suppliers)) ?_suppliers(alerts.suppliers),
      ?_lowStock(alerts.stock),
      if (_on(NoticeKind.subscription)) ?_subscription(alerts.subscription),
    ];
  }

  PlannedNotice? _morningSummary(StoreAlerts a) {
    final debts = a.debts;
    final sales = a.sales;
    if (debts == null || sales == null) return null;
    final net = debts.yesterdayNet;
    final change = net.startsWith('-') ? formatShekel(net) : '+${formatShekel(net)}';
    return PlannedNotice(NoticeKind.morning, t.noticeMorningTitle, [
      t.noticeMorningDebts(formatShekel(debts.totalRemaining), debts.customers),
      if (!_isZero(net)) t.noticeMorningDebtsChange(change),
      t.noticeMorningSales(formatShekel(sales.yesterdayTotal), sales.yesterdayCount),
      if (a.suppliers case final s? when s.owingCount > 0) t.noticeMorningSuppliers(formatShekel(s.owedTotal)),
    ]);
  }

  PlannedNotice? _debtsDue(DebtAlert? debts) {
    if (debts == null || (debts.dueToday.count == 0 && debts.overdue.count == 0)) return null;
    return PlannedNotice(NoticeKind.debtsDue, t.noticeDebtsTitle, [
      if (debts.dueToday.count > 0) t.noticeDebtsDueToday(debts.dueToday.count, formatShekel(debts.dueToday.amount)),
      if (debts.overdue.count > 0) t.noticeDebtsOverdue(debts.overdue.customers, formatShekel(debts.overdue.amount)),
    ]);
  }

  /// Each late supplier once a week; one that is paid up leaves the memory, so a new debt to it
  /// is reminded about from its own first week.
  PlannedNotice? _suppliers(SupplierAlert? suppliers) {
    if (suppliers == null) return null;
    final lateIds = {for (final s in suppliers.late) s.id};
    memory.suppliers.removeWhere((id, _) => !lateIds.contains(id));
    final due = [
      for (final s in suppliers.late)
        if (_daysSince(memory.suppliers[s.id]) >= supplierRepeatDays) s,
    ];
    if (due.isEmpty) return null;
    for (final s in due) {
      memory.suppliers[s.id] = _today;
    }
    const shown = 3;
    return PlannedNotice(NoticeKind.suppliers, t.noticeSuppliersTitle, [
      for (final s in due.take(shown)) t.noticeSupplierLine(s.name, formatShekel(s.balance), s.days),
      if (due.length > shown) t.noticeSuppliersMore(due.length - shown),
    ]);
  }

  /// Only products that went under their minimum since the last check (all of them the first time).
  PlannedNotice? _lowStock(StockAlert stock) {
    final current = stock.lowIds.toSet();
    final fresh = current.difference(memory.lowIds);
    memory.lowIds = current;
    if (!_on(NoticeKind.lowStock) || fresh.isEmpty) return null;
    return PlannedNotice(NoticeKind.lowStock, t.noticeLowStockTitle, [
      t.noticeLowStockNew(fresh.length),
      if (stock.names.isNotEmpty) stock.names.take(4).join('، '),
      t.noticeLowStockTotals(stock.lowCount, stock.outCount),
    ]);
  }

  PlannedNotice? _subscription(SubscriptionAlert? sub) {
    if (sub == null || !sub.expiring) return null;
    return PlannedNotice(NoticeKind.subscription, t.noticeSubscriptionTitle, [t.noticeSubscriptionBody(sub.daysLeft)]);
  }

  /// Today's summary; marks it handled.
  PlannedNotice? evening(StoreAlerts alerts) {
    memory.days['evening'] = _today;
    final sales = alerts.sales;
    if (sales == null) return null;
    return PlannedNotice(NoticeKind.evening, t.noticeEveningTitle, [
      t.noticeEveningSales(formatShekel(sales.todayTotal), sales.todayCount),
      if (sales.todayNetProfit case final net?) t.noticeEveningProfit(formatShekel(net)),
      t.noticeEveningCollected(formatShekel(sales.todayCollected)),
    ]);
  }

  /// Notices the phone decides alone: held carts in the evening, sales waiting to be sent.
  List<PlannedNotice> local(LocalFacts facts) {
    final notices = <PlannedNotice>[];
    if (heldCartsDue) {
      memory.days['heldCarts'] = _today;
      if (facts.heldCarts > 0) {
        notices.add(PlannedNotice(NoticeKind.heldCarts, t.noticeHeldTitle, [t.noticeHeldBody(facts.heldCarts)]));
      }
    }
    final oldest = facts.oldestPendingAt;
    if (facts.pending == 0 || oldest == null) {
      memory.unsyncedAt = null;
    } else if (_on(NoticeKind.unsynced) &&
        now.difference(oldest) >= unsyncedAfter &&
        (memory.unsyncedAt == null || now.difference(memory.unsyncedAt!) >= unsyncedRepeat)) {
      memory.unsyncedAt = now;
      notices.add(
        PlannedNotice(NoticeKind.unsynced, t.noticeUnsyncedTitle, [
          t.noticeUnsyncedBody(facts.pending, now.difference(oldest).inHours),
        ]),
      );
    }
    return notices;
  }

  int _daysSince(String? date) {
    final then = date == null ? null : DateTime.tryParse(date);
    if (then == null) return 1 << 30;
    return DateTime(now.year, now.month, now.day).difference(then).inDays;
  }

  static bool _isZero(String amount) => RegExp(r'^-?0*(\.0*)?$').hasMatch(amount.trim());
}
