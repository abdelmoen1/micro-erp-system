import 'dart:convert';

/// Each kind of phone notification. The index + 1 is its Android notification id, so a newer
/// notice of a kind replaces the older one instead of piling up.
enum NoticeKind {
  /// «ملخص الصباح»: the customers' debts, yesterday's sales, what the store owes its suppliers.
  morning(money: true, slot: NoticeSlot.morning),

  /// Debts due today and overdue ones.
  debtsDue(money: true, slot: NoticeSlot.morning),

  /// Suppliers whose oldest unpaid delivery is a week old or more (weekly per supplier).
  suppliers(money: true, slot: NoticeSlot.morning),

  /// Products that newly went under their minimum.
  lowStock(money: false, slot: NoticeSlot.morning),

  /// The trial or subscription ends within days.
  subscription(money: true, slot: NoticeSlot.morning),

  /// Sales and payments kept on the phone and not sent for hours.
  unsynced(money: false, slot: NoticeSlot.anytime),

  /// Carts put aside at the till and still open in the evening.
  heldCarts(money: false, slot: NoticeSlot.evening),

  /// «ملخص آخر اليوم»: today's sales, net profit, money taken.
  evening(money: true, slot: NoticeSlot.evening);

  const NoticeKind({required this.money, required this.slot});

  /// Owner / manager only (the server gives staff no money figures).
  final bool money;
  final NoticeSlot slot;

  int get notificationId => index + 1;
}

enum NoticeSlot { morning, evening, anytime }

/// What this phone notifies about and when. Kept on the phone (each phone chooses its own).
class NoticePrefs {
  const NoticePrefs({this.disabled = const {}, this.morningMinutes = 8 * 60, this.eveningMinutes = 21 * 60});

  factory NoticePrefs.fromJson(Map<String, dynamic> json) => NoticePrefs(
    disabled: {
      for (final name in json['disabled'] as List<dynamic>? ?? const [])
        ...NoticeKind.values.where((k) => k.name == name),
    },
    morningMinutes: _minutes(json['morning'], 8 * 60),
    eveningMinutes: _minutes(json['evening'], 21 * 60),
  );

  static NoticePrefs decode(String? raw) {
    if (raw == null || raw.isEmpty) return const NoticePrefs();
    try {
      return NoticePrefs.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return const NoticePrefs();
    }
  }

  static int _minutes(Object? v, int fallback) => v is num && v >= 0 && v < 24 * 60 ? v.toInt() : fallback;

  static const storageKey = 'notices.prefs';

  final Set<NoticeKind> disabled;

  /// Minutes after local midnight.
  final int morningMinutes;
  final int eveningMinutes;

  bool isOn(NoticeKind kind) => !disabled.contains(kind);

  NoticePrefs copyWith({Set<NoticeKind>? disabled, int? morningMinutes, int? eveningMinutes}) => NoticePrefs(
    disabled: disabled ?? this.disabled,
    morningMinutes: morningMinutes ?? this.morningMinutes,
    eveningMinutes: eveningMinutes ?? this.eveningMinutes,
  );

  NoticePrefs toggled(NoticeKind kind, bool on) =>
      copyWith(disabled: on ? ({...disabled}..remove(kind)) : {...disabled, kind});

  String encode() => jsonEncode({
    'disabled': [for (final k in disabled) k.name],
    'morning': morningMinutes,
    'evening': eveningMinutes,
  });
}
