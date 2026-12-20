import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/motion/motion.dart';
import '../../core/providers.dart';
import '../../core/theme/hisbah_tokens.dart';
import '../../core/widgets/ltr_value.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../auth/application/session_controller.dart';
import '../goods/presentation/purchases_screen.dart';
import '../goods/presentation/supplier_screens.dart' show SuppliersScreen;
import '../more/presentation/more_widgets.dart' show pushScreen;
import '../products/presentation/stock_lists_screen.dart';
import '../returns/presentation/period_list.dart';
import '../returns/presentation/returns_screen.dart';
import '../sale/presentation/checkout_screen.dart' show paymentMethodIcon, paymentMethodLabel;
import '../sale/presentation/sale_detail_screen.dart';
import '../sale/presentation/sales_history_screen.dart';
import '../shell/app_shell.dart';
import '../stock_count/presentation/catch_up_screen.dart' show CountHomeCard;
import 'accounts_screen.dart';
import '../assistant/presentation/assistant_screen.dart' show AssistantHomeCard;
import 'dashboard.dart';
import 'drilldown_screens.dart';
import 'net_profit_screen.dart';

/// Home tab (owner / manager landing): today's sales, debts, shortcuts and latest invoices.
class HomeDashboard extends ConsumerWidget {
  const HomeDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final dashboard = ref.watch(dashboardProvider);

    // The skeleton cross-fades into the figures; a pull-to-refresh keeps the page and only the
    // numbers that changed count to their new value.
    return FadeSwitcher(
      child: dashboard.when(
        loading: () => const Padding(
          key: ValueKey('home.loading'),
          padding: EdgeInsets.only(top: 8),
          child: LoadingView.detail(padding: EdgeInsets.zero),
        ),
        error: (_, _) => Padding(
          key: const ValueKey('home.error'),
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: ErrorView(message: t.homeLoadError, onRetry: () => ref.invalidate(dashboardProvider)),
        ),
        data: (today) => _Dashboard(key: const ValueKey('home.data'), today: today),
      ),
    );
  }
}

/// The page's one orchestrated moment: on first show the hero, then the tiles, then the lists
/// arrive in a quick cascade (about half a second in all). It does not replay on refresh.
class _Dashboard extends StatelessWidget {
  const _Dashboard({super.key, required this.today});

  final TodayDashboard today;

  static Widget _step(int i, Widget child) => EntranceFade(
    delay: Duration(milliseconds: 55 * i),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final profit = today.profit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A store back after a time without the app (or mid-count) is pointed to the count first.
        const CountHomeCard(),
        // 2.0: ask the assistant (shown only when the server has it on).
        const AssistantHomeCard(),
        _step(0, _TodayCard(today: today)),
        const SizedBox(height: 14),
        _step(
          1,
          _StatRow(
            first: _StatTile(
              key: const Key('home.cash'),
              icon: Icons.payments_outlined,
              label: t.homeCash,
              amount: today.cashSales,
              onTap: () => _openSales(context, SalesType.cash),
            ),
            second: _StatTile(
              key: const Key('home.credit'),
              icon: Icons.schedule_rounded,
              label: t.homeCredit,
              amount: today.creditSales,
              tone: StatusTone.info,
              onTap: () => _openSales(context, SalesType.onCredit),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _step(
          2,
          _StatRow(
            // Owners and managers see what the day earned past cost and running costs; the
            // collections stay one tap further in. Staff (no costs) keep the collections here.
            first: profit != null
                ? _StatTile(
                    key: const Key('home.netProfit'),
                    icon: profit.isLoss ? Icons.trending_down_rounded : Icons.trending_up_rounded,
                    label: t.homeNetProfit,
                    amount: profit.net,
                    note: profit.isLoss ? t.homeNetLossNote : t.homeNetProfitNote,
                    tone: profit.isLoss ? StatusTone.error : StatusTone.paid,
                    onTap: () => pushScreen<void>(context, NetProfitScreen(today: today)),
                  )
                : _StatTile(
                    key: const Key('home.collected'),
                    icon: Icons.savings_outlined,
                    label: t.homeCollectedToday,
                    amount: today.collectedTotal,
                    note: t.homeCollectionsSplit(formatShekel(today.collectedAtSale), formatShekel(today.debtRepayments)),
                    onTap: () => pushScreen<void>(context, CollectionsScreen(today: today)),
                  ),
            second: _StatTile(
              key: const Key('home.outstanding'),
              icon: Icons.account_balance_wallet_outlined,
              label: t.homeOutstandingDebts,
              amount: today.outstandingDebt,
              note: t.homeCustomersWithDebt(today.customersWithDebt),
              tone: StatusTone.error,
              onTap: () => pushScreen<void>(context, const DebtorsScreen()),
            ),
          ),
        ),
        if (today.purchasesTotal != null) ...[
          const SizedBox(height: 12),
          _step(
            3,
            _StatRow(
              first: _StatTile(
                key: const Key('home.purchases'),
                icon: Icons.local_shipping_outlined,
                label: t.homePurchasesToday,
                amount: today.purchasesTotal!,
                note: t.homeOwedSuppliers(formatShekel(today.owedToSuppliers)),
                tone: StatusTone.warning,
                onTap: () => pushScreen<void>(context, const PurchasesScreen(period: ListPeriod.today)),
              ),
              second: _StatTile(
                key: const Key('home.returns'),
                icon: Icons.assignment_return_outlined,
                label: t.homeReturnsToday,
                amount: today.returnsTotal,
                note: t.homeReturnsCount(today.returnsCount),
                tone: StatusTone.warning,
                onTap: () => pushScreen<void>(context, const ReturnsScreen(period: ListPeriod.today)),
              ),
            ),
          ),
        ],
        if (today.moneyIn case final rows?) ...[
          const SizedBox(height: 22),
          _step(
            4,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: _SectionTitle(t.homeByAccount)),
                    TextButton(
                      key: const Key('home.accounts'),
                      onPressed: () => pushScreen<void>(context, const AccountsScreen()),
                      child: Text(t.accAll),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _MoneyIn(rows: rows),
              ],
            ),
          ),
        ],
        const SizedBox(height: 22),
        _step(
          4,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionTitle(t.homeAttention),
              const SizedBox(height: 10),
              _Attention(today: today),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _step(
          5,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [_SectionTitle(t.homeShortcuts), const SizedBox(height: 10), const _Shortcuts()],
          ),
        ),
        const SizedBox(height: 22),
        _step(
          6,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionTitle(t.homeRecentInvoices),
              const SizedBox(height: 10),
              _RecentInvoices(invoices: today.recentInvoices),
            ],
          ),
        ),
      ],
    );
  }
}

/// Today's sales as the figure counts them: active invoices of [type], or all of them.
void _openSales(BuildContext context, SalesType type) =>
    pushScreen<void>(context, SalesHistoryScreen(type: type, activeOnly: true));

/// Teal hero: greeting, date and today's sales total. The whole card opens today's invoices.
class _TodayCard extends ConsumerWidget {
  const _TodayCard({required this.today});

  final TodayDashboard today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final name = session is SignedIn ? session.user.name.trim() : '';
    final locale = Localizations.localeOf(context).toLanguageTag();
    final hidden = ref.watch(hideAmountsProvider);
    const onTeal = HisbahColors.onPrimary;
    const onTealMuted = Color(0xCCFFFFFF);

    return PressScale(
      scale: .985,
      child: Container(
        key: const Key('home.today'),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(HisbahRadius.card + 4),
          gradient: const LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            // Secondary into brand teal: the same identity, lighter than the old pressed-teal end.
            colors: [HisbahColors.secondary, HisbahColors.primary],
          ),
          boxShadow: const [BoxShadow(color: Color(0x29176D73), blurRadius: 16, offset: Offset(0, 6))],
        ),
        child: Stack(
          children: [
            // Decorative rings in the top corner.
            PositionedDirectional(
              top: -40,
              end: -30,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0x1FFFFFFF), width: 22),
                ),
              ),
            ),
            PositionedDirectional(
              bottom: -24,
              end: 70,
              child: Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x14FFFFFF)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (name.isNotEmpty)
                    Padding(
                      // Clear of the eye in the top corner.
                      padding: const EdgeInsetsDirectional.only(end: 48),
                      child: Text(
                        t.homeGreeting(name),
                        style: const TextStyle(color: onTeal, fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                    ),
                  Text(
                    DateFormat.MMMMEEEEd(locale).format(DateTime.now()),
                    style: const TextStyle(color: onTealMuted, fontSize: 13),
                  ),
                  const SizedBox(height: 18),
                  Text(t.homeTodaySales, style: const TextStyle(color: onTealMuted, fontSize: 14)),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: _Amount(
                      today.netSales,
                      key: const Key('home.totalSales'),
                      hidden: hidden,
                      count: true,
                      style: const TextStyle(color: onTeal, fontSize: 34, fontWeight: FontWeight.w800, height: 1.2),
                    ),
                  ),
                  // A return comes off the figure above; this says by how much, so it adds up.
                  if (today.hasReturns && !hidden)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        t.salesNetOfReturns(formatShekel(today.returnsTotal), formatShekel(today.totalSales)),
                        key: const Key('home.salesReturns'),
                        style: const TextStyle(color: onTealMuted, fontSize: 13),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(color: const Color(0x26FFFFFF), borderRadius: BorderRadius.circular(999)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.receipt_long_outlined, size: 16, color: onTeal),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            t.homeInvoicesCount(today.invoicesCount),
                            style: const TextStyle(color: onTeal, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(key: const Key('home.today.open'), onTap: () => _openSales(context, SalesType.all)),
              ),
            ),
            // Above the card's own tap: the eye only hides or shows the figure.
            PositionedDirectional(
              top: 10,
              end: 10,
              child: Material(
                color: const Color(0x26FFFFFF),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: IconButton(
                  key: const Key('home.today.eye'),
                  tooltip: hidden ? t.homeShowAmounts : t.homeHideAmounts,
                  onPressed: () => ref.read(hideAmountsProvider.notifier).toggle(),
                  icon: Icon(hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: onTeal),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// «التحصيل حسب الحساب»: for the owner, where today's money is (the drawer, PalPay, Jawwal Pay, the
/// bank) and which of the store's accounts, from sales and debts together.
class _MoneyIn extends StatelessWidget {
  const _MoneyIn({required this.rows});

  final List<MoneyIn> rows;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return DecoratedBox(
      key: const Key('home.moneyIn'),
      decoration: BoxDecoration(
        color: HisbahColors.surface,
        borderRadius: BorderRadius.circular(HisbahRadius.card),
        border: Border.all(color: HisbahColors.border),
      ),
      child: rows.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Text(t.homeByAccountNone, style: const TextStyle(color: HisbahColors.inkMuted)),
            )
          : Column(
              children: [
                for (var i = 0; i < rows.length; i++)
                  InkWell(
                    key: Key('home.moneyIn.$i'),
                    // An account row opens its balance and movements; cash has no account.
                    onTap: rows[i].accountId == null
                        ? null
                        : () => pushScreen<void>(
                            context,
                            AccountDetailScreen(accountId: rows[i].accountId!, title: rows[i].accountName ?? ''),
                          ),
                    child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: i == 0 ? null : const Border(top: BorderSide(color: HisbahColors.border)),
                    ),
                    child: Row(
                      children: [
                        Builder(
                          builder: (_) {
                            final (icon, color) = paymentMethodIcon(rows[i].method);
                            return Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: .1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(icon, size: 20, color: color),
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rows[i].method == 'cash'
                                    ? paymentMethodLabel(t, 'cash')
                                    : '${paymentMethodLabel(t, rows[i].method)} · ${rows[i].accountName ?? t.homeAccountUnknown}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                t.homeByAccountNote(formatShekel(rows[i].sales), formatShekel(rows[i].repayments)),
                                style: const TextStyle(fontSize: 12, color: HisbahColors.inkMuted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _Amount(
                          rows[i].total,
                          count: true,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: HisbahColors.ink),
                        ),
                        if (rows[i].accountId != null)
                          const Icon(Icons.chevron_left_rounded, color: HisbahColors.inkMuted),
                      ],
                    ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// M-10 «يحتاج انتباهك»: overdue and due-today debts, low and negative stock (US-0801 AC3).
class _Attention extends StatelessWidget {
  const _Attention({required this.today});

  final TodayDashboard today;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (!today.needsAttention) {
      return Text(
        t.homeAllClear,
        key: const Key('home.allClear'),
        style: const TextStyle(color: HisbahColors.inkMuted),
      );
    }
    final rows = [
      if (today.overdueCount > 0)
        (
          Icons.schedule_rounded,
          t.homeOverdueAlert(today.overdueCount),
          formatShekel(today.overdueAmount),
          StatusTone.error,
          const DebtorsScreen() as Widget,
        ),
      if (today.dueTodayCount > 0)
        (Icons.event_outlined, t.homeDueTodayAlert(today.dueTodayCount), null, StatusTone.info, const DebtorsScreen() as Widget),
      if (today.lowStockCount > 0)
        (Icons.inventory_2_outlined, t.homeLowStockAlert(today.lowStockCount), null, StatusTone.warning, const LowStockScreen() as Widget),
      if (today.negativeStockCount > 0)
        (Icons.warning_amber_rounded, t.homeNegativeAlert(today.negativeStockCount), null, StatusTone.error, const NegativeStockScreen() as Widget),
    ];
    return DecoratedBox(
      key: const Key('home.attention'),
      decoration: BoxDecoration(
        color: HisbahColors.surface,
        borderRadius: BorderRadius.circular(HisbahRadius.card),
        border: Border.all(color: HisbahColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            InkWell(
              key: Key('home.attention.$i'),
              onTap: () => pushScreen<void>(context, rows[i].$5),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: i == 0 ? null : const Border(top: BorderSide(color: HisbahColors.border)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: rows[i].$4.bg, borderRadius: BorderRadius.circular(10)),
                      child: Icon(rows[i].$1, size: 20, color: rows[i].$4.fg),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(rows[i].$2, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                    if (rows[i].$3 != null)
                      LtrValue(
                        rows[i].$3!,
                        style: TextStyle(fontWeight: FontWeight.w700, color: rows[i].$4.fg),
                      ),
                    const Icon(Icons.chevron_left_rounded, color: HisbahColors.inkMuted),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: first),
        const SizedBox(width: 12),
        Expanded(child: second),
      ],
    ),
  );
}

class _StatTile extends StatelessWidget {
  const _StatTile({super.key, required this.icon, required this.label, required this.amount, required this.onTap, this.note, this.tone});

  final IconData icon;
  final String label;
  final String amount;
  final String? note;
  final VoidCallback onTap;

  /// Null uses the brand teal.
  final StatusTone? tone;

  @override
  Widget build(BuildContext context) {
    final fg = tone?.fg ?? HisbahColors.primary;
    final bg = tone?.bg ?? HisbahColors.primaryTint;

    return PressScale(
      child: Material(
        color: HisbahColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HisbahRadius.card),
          side: const BorderSide(color: HisbahColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon and label share one line, so the figure sits higher and the tile is
                // shorter: more of the day in sight without scrolling (UX pass 2026-12).
                Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
                      child: Icon(icon, size: 18, color: fg),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 2,
                        style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const Icon(Icons.chevron_left_rounded, size: 20, color: HisbahColors.inkSubtle),
                  ],
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: _Amount(
                    amount,
                    count: true,
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: HisbahColors.ink),
                  ),
                ),
                if (note != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    note!,
                    style: TextStyle(fontSize: 12, color: fg, fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Amount with the shekel sign, laid out LTR inside the RTL screen ("1,250.00 ₪").
class _Amount extends StatelessWidget {
  const _Amount(this.amount, {super.key, required this.style, this.hidden = false, this.count = false});

  final String amount;
  final TextStyle style;

  /// The green card's eye is closed: «•••• ₪» instead of the figure.
  final bool hidden;

  /// Counts up to the figure (the dashboard's totals); list rows show it at once.
  final bool count;

  @override
  Widget build(BuildContext context) {
    final symbol = AppLocalizations.of(context).currencySymbol;
    Widget text(String figure) => Text('$figure $symbol', textDirection: TextDirection.ltr, maxLines: 1, style: style);

    // Closing or opening the eye cross-fades the figure and the dots.
    return AnimatedSwitcher(
      duration: HisbahMotion.of(context, HisbahMotion.fast),
      layoutBuilder: (current, previous) =>
          Stack(alignment: AlignmentDirectional.centerStart, children: [...previous, ?current]),
      child: hidden
          ? KeyedSubtree(key: const ValueKey('hidden'), child: text(hiddenAmount))
          : KeyedSubtree(
              key: const ValueKey('shown'),
              child: count
                  ? CountUp(amount: amount, format: formatMoney, builder: (_, figure) => text(figure))
                  : text(formatMoney(amount)),
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: HisbahColors.ink),
    ),
  );
}

/// The accounting registers one press from Home. Selling stays on the bar's centre button; costs
/// (suppliers, purchases) stay with the owner and managers.
class _Shortcuts extends ConsumerWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final manager = session is SignedIn && session.user.canOverride;
    void open(AppTab tab) => StatefulNavigationShell.of(context).goBranch(tab.index);

    final tiles = [
      if (manager)
        _Shortcut(
          key: const Key('home.shortcut.suppliers'),
          icon: Icons.local_shipping_outlined,
          label: t.suppliersTitle,
          filled: true,
          onTap: () => pushScreen<void>(context, const SuppliersScreen()),
        ),
      _Shortcut(
        key: const Key('home.shortcut.customers'),
        icon: Icons.group_outlined,
        label: t.tabCustomers,
        onTap: () => open(AppTab.customers),
      ),
      _Shortcut(
        key: const Key('home.shortcut.products'),
        icon: Icons.inventory_2_outlined,
        label: t.tabProducts,
        onTap: () => open(AppTab.products),
      ),
      _Shortcut(
        key: const Key('home.shortcut.sales'),
        icon: Icons.receipt_long_outlined,
        label: t.salesTitle,
        onTap: () => pushScreen<void>(context, const SalesHistoryScreen()),
      ),
      if (manager)
        _Shortcut(
          key: const Key('home.shortcut.purchases'),
          icon: Icons.shopping_bag_outlined,
          label: t.purchasesTitle,
          onTap: () => pushScreen<void>(context, const PurchasesScreen()),
        ),
      if (manager)
        _Shortcut(
          key: const Key('home.shortcut.returns'),
          icon: Icons.assignment_return_outlined,
          label: t.returnsTitle,
          onTap: () => pushScreen<void>(context, const ReturnsScreen()),
        ),
    ];

    return Column(
      children: [
        for (var row = 0; row < tiles.length; row += 3) ...[
          if (row > 0) const SizedBox(height: 10),
          Row(
            children: [
              for (var i = row; i < row + 3; i++) ...[
                if (i > row) const SizedBox(width: 10),
                Expanded(child: i < tiles.length ? tiles[i] : const SizedBox.shrink()),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({super.key, required this.icon, required this.label, required this.onTap, this.filled = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? HisbahColors.onPrimary : HisbahColors.primary;

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        scale: .94,
        child: Material(
          color: filled ? HisbahColors.primary : HisbahColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(HisbahRadius.button),
            side: filled ? BorderSide.none : const BorderSide(color: HisbahColors.border),
          ),
          elevation: filled ? 0 : 1,
          shadowColor: HisbahColors.shadow,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(HisbahRadius.button),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 84),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 26, color: fg),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: fg),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentInvoices extends StatelessWidget {
  const _RecentInvoices({required this.invoices});

  final List<RecentInvoice> invoices;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: HisbahColors.surface,
        borderRadius: BorderRadius.circular(HisbahRadius.card),
        border: Border.all(color: HisbahColors.border),
      ),
      child: invoices.isEmpty
          ? Padding(
              key: const Key('home.noInvoices'),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
              child: Column(
                children: [
                  const Icon(Icons.receipt_long_outlined, size: 36, color: HisbahColors.inkSubtle),
                  const SizedBox(height: 10),
                  Text(
                    t.homeNoInvoices,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    t.homeNoInvoicesBody,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, height: 1.5, color: HisbahColors.inkMuted),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                for (final (i, invoice) in invoices.take(5).indexed) ...[
                  if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16, color: HisbahColors.border),
                  _InvoiceRow(invoice: invoice),
                ],
              ],
            ),
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({required this.invoice});

  final RecentInvoice invoice;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final tone = invoice.onCredit ? StatusTone.info : null;
    final fg = tone?.fg ?? HisbahColors.primary;
    final bg = tone?.bg ?? HisbahColors.primaryTint;
    final time = invoice.createdAt == null ? null : DateFormat.Hm('en').format(invoice.createdAt!);

    return InkWell(
      key: Key('home.invoice.${invoice.id}'),
      onTap: () => pushScreen<void>(context, SaleDetailScreen(saleId: invoice.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: bg,
              child: Icon(invoice.onCredit ? Icons.schedule_rounded : Icons.payments_outlined, size: 20, color: fg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    invoice.customerName ?? t.homeWalkIn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    [invoice.onCredit ? t.homeCredit : t.homeCash, ?time].join(' · '),
                    style: const TextStyle(fontSize: 12, color: HisbahColors.inkMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _Amount(invoice.amount, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
