import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sqflite/sqflite.dart';
import 'package:workmanager/workmanager.dart';

import '../../../core/api/api_client.dart';
import '../../../core/config/env.dart';
import '../../../core/offline/offline_store.dart';
import '../../../core/storage/key_value_store.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/notice_prefs.dart';
import '../domain/store_alerts.dart';
import 'notice_planner.dart';
import 'notice_runner.dart';

/// Android only: the local notifications plugin and WorkManager's periodic check. Everything here
/// is a no-op elsewhere (desktop runs, widget tests).
abstract final class NoticeService {
  static const _task = 'hisbah.notices';
  static const _channelId = 'hisbah.alerts';
  static const icon = 'ic_stat_hisbah';

  /// Android may run the check later than asked (battery saving); half an hour keeps the morning
  /// notice close to its time without waking the phone often. The server is called only twice a day.
  static const frequency = Duration(minutes: 30);

  static bool get supported => !kIsWeb && Platform.isAndroid;

  static final plugin = FlutterLocalNotificationsPlugin();

  /// The kind of the notification the user tapped, for the app to open the matching screen.
  static final tapped = ValueNotifier<NoticeKind?>(null);

  /// Called once from main(). Never throws: notifications are a convenience, not a reason not to start.
  static Future<void> start() async {
    if (!supported) return;
    try {
      await _initPlugin(onTap: (response) => tapped.value = _kind(response.payload));
      final launch = await plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) tapped.value = _kind(launch!.notificationResponse?.payload);

      await Workmanager().initialize(noticeCallbackDispatcher);
      await Workmanager().registerPeriodicTask(
        _task,
        _task,
        frequency: frequency,
        existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
        constraints: Constraints(networkType: NetworkType.notRequired),
      );
    } on Object catch (e) {
      debugPrint('Notifications unavailable: $e');
    }
  }

  static Future<void> _initPlugin({DidReceiveNotificationResponseCallback? onTap}) => plugin.initialize(
    settings: const InitializationSettings(android: AndroidInitializationSettings(icon)),
    onDidReceiveNotificationResponse: onTap,
  );

  static NoticeKind? _kind(String? payload) => NoticeKind.values.where((k) => k.name == payload).firstOrNull;

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// Android 13+ asks once; older phones always allow. Null where unsupported.
  static Future<bool?> requestPermission() async => supported ? await _android?.requestNotificationsPermission() : null;

  static Future<bool?> enabled() async => supported ? await _android?.areNotificationsEnabled() : null;

  /// The check, with this process's own API client and local database. [offline] is the app's
  /// open database when run in the foreground; the background opens and closes its own.
  static Future<List<PlannedNotice>> check({KeyValueStore? store, OfflineStore? offline}) async {
    if (!supported) return const [];
    final kv = store ?? SecureKeyValueStore();
    final api = ApiClient(baseUrl: Env.apiBaseUrl, readToken: () => kv.read(AuthRepository.tokenKey));
    final ownDb = offline == null ? OfflineStore(databaseFactorySqflitePlugin) : null;
    final db = offline ?? ownDb!;
    final t = lookupAppLocalizations(const Locale('ar'));
    try {
      return await NoticeRunner(
        store: kv,
        t: t,
        sink: _LocalSink(t),
        fetchAlerts: () async {
          final body = await api.get('/alerts');
          return StoreAlerts.fromJson(body['data'] as Map<String, dynamic>? ?? const {});
        },
        localFacts: (storeId) async {
          var pending = 0;
          DateTime? oldest;
          try {
            if (await db.available) {
              pending = (await db.counts()).pending;
              oldest = await db.oldestPendingAt();
            }
          } on Object {
            // No local database: nothing is queued on this phone.
          }
          return LocalFacts(
            pending: pending,
            oldestPendingAt: oldest,
            heldCarts: await NoticeRunner.heldCartCount(kv, storeId),
          );
        },
      ).run();
    } finally {
      await ownDb?.close();
    }
  }

  /// Notifications of the signed-out user are removed with the session.
  static Future<void> clearAll() async {
    if (supported) await plugin.cancelAll();
  }
}

class _LocalSink implements NoticeSink {
  _LocalSink(this.t);

  final AppLocalizations t;

  @override
  Future<void> show(PlannedNotice notice) => NoticeService.plugin.show(
    id: notice.kind.notificationId,
    title: notice.title,
    body: notice.body,
    payload: notice.kind.name,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        NoticeService._channelId,
        t.noticeChannelName,
        channelDescription: t.noticeChannelDescription,
        icon: NoticeService.icon,
        color: const Color(0xFF10565B),
        styleInformation: BigTextStyleInformation(notice.body, contentTitle: notice.title),
        category: AndroidNotificationCategory.reminder,
      ),
    ),
  );
}

/// WorkManager's entry point, in its own background engine.
@pragma('vm:entry-point')
void noticeCallbackDispatcher() {
  Workmanager().executeTask((task, _) async {
    try {
      await NoticeService._initPlugin();
      await NoticeService.check();
    } on Object catch (e) {
      debugPrint('Notice check failed: $e');
    }
    // Always «done»: a failed check is simply the next one's job, never a retry storm.
    return true;
  });
}
