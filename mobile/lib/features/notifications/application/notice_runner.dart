import 'dart:convert';

import '../../../core/storage/key_value_store.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/app_user.dart';
import '../../sale/application/held_carts.dart';
import '../domain/notice_prefs.dart';
import '../domain/store_alerts.dart';
import 'notice_planner.dart';

/// Shows notifications on the phone (flutter_local_notifications on Android; a fake in tests).
abstract interface class NoticeSink {
  Future<void> show(PlannedNotice notice);
}

/// One check: run every half hour or so by Android's WorkManager, and when the app comes to the
/// foreground (so a phone that delays background work still gets its notices when opened).
/// Calls the server only when a morning or evening notice is due.
class NoticeRunner {
  NoticeRunner({
    required this.store,
    required this.fetchAlerts,
    required this.localFacts,
    required this.sink,
    required this.t,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final KeyValueStore store;
  final Future<StoreAlerts> Function() fetchAlerts;

  /// Unsent sales and held carts of [storeId] on this phone.
  final Future<LocalFacts> Function(int storeId) localFacts;
  final NoticeSink sink;
  final AppLocalizations t;
  final DateTime Function() _clock;

  /// Returns the notices shown (for tests and logs).
  Future<List<PlannedNotice>> run() async {
    final user = await _user();
    // A guest's sample store is not a shop to be reminded about.
    if (user == null || user.storeId == null || !user.hasAccess || user.isGuest) return const [];
    if (await store.read(AuthRepository.tokenKey) == null) return const [];

    final memoryKey = NoticeMemory.storageKey(user.id);
    final memory = NoticeMemory.decode(await store.read(memoryKey));
    final planner = NoticePlanner(
      t: t,
      prefs: NoticePrefs.decode(await store.read(NoticePrefs.storageKey)),
      memory: memory,
      now: _clock(),
      withMoney: user.role != UserRole.employee,
    );

    final notices = <PlannedNotice>[];
    if (planner.morningMissed) memory.days['morning'] = dateKey(planner.now);
    if (planner.needsServer) {
      StoreAlerts? alerts;
      try {
        alerts = await fetchAlerts();
      } on Object {
        // No connection or the server is asleep: the morning / evening notices wait for the next check.
      }
      if (alerts != null) {
        if (planner.morningDue) notices.addAll(planner.morning(alerts));
        if (planner.eveningSummaryDue) {
          if (planner.evening(alerts) case final summary?) notices.add(summary);
        }
      }
    }
    notices.addAll(planner.local(await localFacts(user.storeId!)));

    for (final notice in notices) {
      await sink.show(notice);
    }
    await store.write(memoryKey, memory.encode());
    return notices;
  }

  Future<AppUser?> _user() async {
    try {
      final raw = await store.read(AuthRepository.userKey);
      return raw == null ? null : AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  /// How many carts are held at this phone's till for [storeId].
  static Future<int> heldCartCount(KeyValueStore store, int storeId) async {
    try {
      final raw = await store.read(HeldCartsController.storageKey(storeId));
      return raw == null || raw.isEmpty ? 0 : (jsonDecode(raw) as List<dynamic>).length;
    } on Object {
      return 0;
    }
  }
}
