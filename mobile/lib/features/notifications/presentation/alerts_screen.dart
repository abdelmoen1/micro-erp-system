import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/store_rules.dart';
import '../../../core/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../core/widgets/ltr_value.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../goods/presentation/supplier_screens.dart' show SupplierScreen;
import '../../home/drilldown_screens.dart' show DebtorsScreen;
import '../../more/presentation/more_widgets.dart' show pushScreen;
import '../../products/presentation/stock_lists_screen.dart' show LowStockScreen;
import '../../sale/application/held_carts.dart';
import '../../sale/presentation/sale_widgets.dart' show LineCard;
import '../../sync/application/sync_engine.dart';
import '../../sync/presentation/sync_screen.dart' show openSyncScreen;
import '../application/notice_service.dart';
import '../domain/store_alerts.dart';
import 'notice_settings_screen.dart';

/// `GET /alerts` for the bell and the «التنبيهات» screen.
final alertsProvider = FutureProvider.autoDispose<StoreAlerts>((ref) async {
  final body = await ref.watch(apiClientProvider).get('/alerts');
  return StoreAlerts.fromJson(body['data'] as Map<String, dynamic>? ?? const {});
});

/// Whether this phone lets the app post notifications (null: not Android).
final noticePermissionProvider = FutureProvider.autoDispose<bool?>((ref) => NoticeService.enabled());

/// How many things need the user now: the bell's badge. Products merely under their minimum are
/// listed on the screen but do not light the badge; products run out do.
int attentionCount(StoreAlerts? alerts, {required int pending, required int held}) {
  final a = alerts;
  return [
    (a?.debts?.overdue.count ?? 0) > 0,
    (a?.debts?.dueToday.count ?? 0) > 0,
    (a?.suppliers?.lateCount ?? 0) > 0,
    (a?.stock.outCount ?? 0) > 0,
    a?.subscription?.expiring ?? false,
    pending > 0,
    held > 0,
  ].where((on) => on).length;
}

/// The bell in the tab header: opens «التنبيهات», with a badge while something needs attention.
class AlertsBell extends ConsumerWidget {
  const AlertsBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final count = attentionCount(
      ref.watch(alertsProvider).value,
      pending: ref.watch(syncEngineProvider.select((s) => s.pending)),
      held: ref.watch(heldCartsProvider.select((h) => h.length)),
    );
    return IconButton(
      key: const Key('header.alerts'),
      tooltip: t.alertsTitle,
      onPressed: () async {
        await pushScreen<void>(context, const AlertsScreen());
        ref.invalidate(alertsProvider);
      },
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: StatusTone.debt.fg,
        label: Text('$count'),
        child: Icon(
          count > 0 ? Icons.notifications_rounded : Icons.notifications_none_rounded,
          color: HisbahColors.primary,
        ),
      ),
    );
  }
}

/// «التنبيهات»: what the notifications are about, live, each row opening where it is handled.
class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final alerts = ref.watch(alertsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.alertsTitle),
        actions: [
          IconButton(
            key: const Key('alerts.settings'),
            tooltip: t.noticeSettingsTitle,
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => pushScreen<void>(context, const NoticeSettingsScreen()),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(alertsProvider.future),
          child: alerts.when(
            loading: () => const LoadingView(),
            error: (_, _) => ListView(
              children: [
                // Offline: what the phone knows on its own is still shown.
                const _LocalRows(alerts: null),
                ErrorView(message: t.alertsLoadError, onRetry: () => ref.invalidate(alertsProvider)),
              ],
            ),
            data: (a) => _AlertsList(alerts: a),
          ),
        ),
      ),
    );
  }
}

class _AlertsList extends ConsumerWidget {
  const _AlertsList({required this.alerts});

  final StoreAlerts alerts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final a = alerts;
    final late = a.suppliers?.late ?? const <LateSupplier>[];
    final pending = ref.watch(syncEngineProvider.select((s) => s.pending));
    final held = ref.watch(heldCartsProvider.select((h) => h.length));
    final calm = attentionCount(a, pending: pending, held: held) == 0 && a.stock.lowCount == 0;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        const _PermissionBanner(),
        if (a.debts != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Expanded(
                  child: _Figure(label: t.alertsDebtsTotal, amount: a.debts!.totalRemaining, tone: StatusTone.debt),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Figure(
                    label: t.alertsOwedSuppliers,
                    amount: a.suppliers?.owedTotal ?? '0.00',
                    tone: StatusTone.warning,
                  ),
                ),
              ],
            ),
          ),
        if (calm)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: EmptyView(icon: Icons.notifications_none_rounded, title: t.homeAllClear),
          )
        else ...[
          _SectionTitle(t.alertsNeedsAttention),
          _LocalRows(alerts: a),
          if (late.isNotEmpty) ...[
            _SectionTitle(t.alertsSuppliersSection),
            LineCard(
              child: Column(
                children: [
                  for (var i = 0; i < late.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _AlertRow(
                      key: Key('alerts.supplier.${late[i].id}'),
                      icon: Icons.local_shipping_outlined,
                      title: late[i].name,
                      sub: t.alertsSupplierSince(late[i].days),
                      amount: late[i].balance,
                      tone: StatusTone.warning,
                      onTap: () =>
                          pushScreen<void>(context, SupplierScreen(supplierId: late[i].id, name: late[i].name)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// The rows that need attention. With [alerts] null (offline) only the phone's own facts show.
class _LocalRows extends ConsumerWidget {
  const _LocalRows({required this.alerts});

  final StoreAlerts? alerts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final a = alerts;
    final debts = a?.debts;
    final stock = a?.stock;
    final pending = ref.watch(syncEngineProvider.select((s) => s.pending));
    final held = ref.watch(heldCartsProvider.select((h) => h.length));
    final router = GoRouter.of(context);

    final rows = <Widget>[
      if (debts != null && debts.overdue.count > 0)
        _AlertRow(
          key: const Key('alerts.overdue'),
          icon: Icons.schedule_rounded,
          title: t.homeOverdueAlert(debts.overdue.count),
          amount: debts.overdue.amount,
          tone: StatusTone.error,
          onTap: () => pushScreen<void>(context, const DebtorsScreen()),
        ),
      if (debts != null && debts.dueToday.count > 0)
        _AlertRow(
          key: const Key('alerts.dueToday'),
          icon: Icons.event_outlined,
          title: t.homeDueTodayAlert(debts.dueToday.count),
          amount: debts.dueToday.amount,
          tone: StatusTone.info,
          onTap: () => pushScreen<void>(context, const DebtorsScreen()),
        ),
      if (stock != null && stock.lowCount > 0)
        _AlertRow(
          key: const Key('alerts.lowStock'),
          icon: Icons.inventory_2_outlined,
          title: t.homeLowStockAlert(stock.lowCount),
          sub: stock.outCount > 0 ? t.alertsOutOfStock(stock.outCount) : null,
          tone: stock.outCount > 0 ? StatusTone.error : StatusTone.warning,
          onTap: () => pushScreen<void>(context, const LowStockScreen()),
        ),
      // App Store 3.1.1: no «days left in the subscription» reminder on iOS.
      if (a?.subscription case final sub? when sub.expiring && !StoreRules.appleReviewSafe)
        _AlertRow(
          key: const Key('alerts.subscription'),
          icon: Icons.workspace_premium_outlined,
          title: t.alertsSubscription(sub.daysLeft),
          tone: StatusTone.partial,
        ),
      if (pending > 0)
        _AlertRow(
          key: const Key('alerts.unsynced'),
          icon: Icons.cloud_upload_outlined,
          title: t.alertsUnsynced(pending),
          tone: StatusTone.offline,
          onTap: () => openSyncScreen(context),
        ),
      if (held > 0)
        _AlertRow(
          key: const Key('alerts.held'),
          icon: Icons.pause_circle_outline_rounded,
          title: t.alertsHeld(held),
          tone: StatusTone.neutral,
          onTap: () {
            Navigator.of(context).pop();
            router.go(Routes.pos);
          },
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return LineCard(
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[if (i > 0) const Divider(height: 1), rows[i]],
        ],
      ),
    );
  }
}

/// Same shape as Home's «يحتاج انتباهك» rows: a toned icon, what it is, the amount, a chevron.
class _AlertRow extends StatelessWidget {
  const _AlertRow({
    super.key,
    required this.icon,
    required this.title,
    required this.tone,
    this.sub,
    this.amount,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? sub;
  final String? amount;
  final StatusTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: tone.bg, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 20, color: tone.fg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                if (sub != null) Text(sub!, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
              ],
            ),
          ),
          if (amount != null) ...[
            const SizedBox(width: 8),
            LtrValue(
              formatShekel(amount!),
              style: TextStyle(fontWeight: FontWeight.w700, color: tone.fg),
            ),
          ],
          if (onTap != null) const Icon(Icons.chevron_left_rounded, color: HisbahColors.inkMuted),
        ],
      ),
    ),
  );
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.amount, required this.tone});

  final String label;
  final String amount;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: HisbahColors.surface,
      borderRadius: BorderRadius.circular(HisbahRadius.card),
      border: Border.all(color: HisbahColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
        const SizedBox(height: 4),
        LtrValue(
          formatShekel(amount),
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: tone.fg),
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 8),
    child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
  );
}

/// Shown when the phone blocks the app's notifications, with the one button that fixes it.
class _PermissionBanner extends ConsumerWidget {
  const _PermissionBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    if (ref.watch(noticePermissionProvider).value != false) return const SizedBox.shrink();
    return Container(
      key: const Key('alerts.permission'),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: StatusTone.warning.bg,
        borderRadius: BorderRadius.circular(HisbahRadius.card),
        border: Border.all(color: StatusTone.warning.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t.alertsPermissionOff,
            style: TextStyle(color: StatusTone.warning.fg, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: () async {
                await NoticeService.requestPermission();
                ref.invalidate(noticePermissionProvider);
              },
              icon: const Icon(Icons.notifications_active_outlined),
              label: Text(t.alertsPermissionAllow),
            ),
          ),
        ],
      ),
    );
  }
}
