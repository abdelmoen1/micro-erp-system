import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/fixed_point.dart';
import '../../core/providers.dart';
import '../../core/theme/hisbah_tokens.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../goods/presentation/supplier_screens.dart' show SupplierScreen, fullTime;
import '../more/domain/accounts.dart';
import '../more/presentation/more_widgets.dart' show pushScreen;
import '../sale/presentation/checkout_screen.dart' show paymentMethodIcon, paymentMethodLabel;
import '../sale/presentation/sale_detail_screen.dart';
import '../sale/presentation/sale_widgets.dart';

/// Every active transfer account with its balance and its in / out per period (owner / manager).
final accountsSummaryProvider = FutureProvider.autoDispose<List<AccountSummary>>(
  (ref) => ref.watch(moreRepositoryProvider).accountsSummary(),
);

/// One account's movements in a period: (account id, `today` | `this_week` | `this_month`).
final accountMovementsProvider = FutureProvider.autoDispose.family<AccountMovements, (int, String)>(
  (ref, key) => ref.watch(moreRepositoryProvider).accountMovements(key.$1, key.$2),
);

/// The three period buttons of the account screens.
class AccountPeriodButtons extends StatelessWidget {
  const AccountPeriodButtons({super.key, required this.selected, required this.onPick});

  final String selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return OptionRow(
      gap: 4,
      children: [
        for (final (period, label) in [('today', t.accToday), ('this_week', t.accWeek), ('this_month', t.accMonth)])
          OptionButton(
            key: Key('accounts.period.$period'),
            label: label,
            selected: selected == period,
            onTap: () => onPick(period),
          ),
      ],
    );
  }
}

/// «الحسابات»: PalPay, Jawwal Pay and the bank, each with what is in it now and what came in and
/// went out today, this week or this month. Tap one for its movements.
class AccountsScreen extends ConsumerStatefulWidget {
  const AccountsScreen({super.key, this.initialPeriod = 'today'});

  final String initialPeriod;

  @override
  ConsumerState<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends ConsumerState<AccountsScreen> {
  late String _period = widget.initialPeriod;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final summary = ref.watch(accountsSummaryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.accTitle)),
      body: SafeArea(
        child: summary.when(
          loading: () => const LoadingView.detail(),
          error: (_, _) => ErrorView(message: t.listLoadError, onRetry: () => ref.invalidate(accountsSummaryProvider)),
          data: (accounts) => accounts.isEmpty
              ? EmptyView(icon: Icons.account_balance_wallet_outlined, title: t.accEmpty)
              : RefreshIndicator(
                  onRefresh: () => ref.refresh(accountsSummaryProvider.future),
                  child: ListView(
                    key: const Key('accounts.list'),
                    padding: const EdgeInsets.all(16),
                    children: [
                      AccountPeriodButtons(selected: _period, onPick: (p) => setState(() => _period = p)),
                      const SizedBox(height: 14),
                      for (final account in accounts) ...[
                        AccountCard(
                          account: account,
                          period: _period,
                          onTap: () async {
                            await pushScreen<void>(
                              context,
                              AccountDetailScreen(accountId: account.id, title: account.name, initialPeriod: _period),
                            );
                            ref.invalidate(accountsSummaryProvider);
                          },
                        ),
                        const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 6),
                      Text(t.accHint, style: const TextStyle(fontSize: 13, height: 1.6, color: HisbahColors.inkMuted)),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

/// One account: who it is on the start side, its balance large on the end side in the provider's
/// colour, and the period's in and out underneath.
class AccountCard extends StatelessWidget {
  const AccountCard({super.key, required this.account, required this.period, this.onTap});

  final AccountSummary account;
  final String period;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final (icon, color) = paymentMethodIcon(account.provider);
    final flow = account.flow(period);
    return Material(
      color: HisbahColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HisbahRadius.card),
        side: const BorderSide(color: HisbahColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('accounts.card.${account.id}'),
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The provider's colour runs down the start edge: PalPay blue, Jawwal purple, bank ink.
              Container(width: 5, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(10)),
                            child: Icon(icon, size: 20, color: color),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  account.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  paymentMethodLabel(t, account.provider),
                                  style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(t.accBalance, style: const TextStyle(fontSize: 12, color: HisbahColors.inkMuted)),
                              Num(
                                shekel(account.balance),
                                key: Key('accounts.balance.${account.id}'),
                                size: 20,
                                weight: FontWeight.w800,
                                color: account.balance.isNegative ? StatusTone.error.fg : color,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: FlowFigure(label: t.accIn, amount: flow.moneyIn, isIn: true)),
                          const SizedBox(width: 8),
                          Expanded(child: FlowFigure(label: t.accOut, amount: flow.moneyOut, isIn: false)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «دخل +120» / «خرج −80» on a soft tone.
class FlowFigure extends StatelessWidget {
  const FlowFigure({super.key, required this.label, required this.amount, required this.isIn});

  final String label;
  final Money amount;
  final bool isIn;

  @override
  Widget build(BuildContext context) {
    final tone = isIn ? StatusTone.success : StatusTone.error;
    final quiet = amount.isZero;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: quiet ? HisbahColors.raised : tone.bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(isIn ? Icons.south_west_rounded : Icons.north_east_rounded, size: 16, color: quiet ? HisbahColors.inkMuted : tone.fg),
              const SizedBox(width: 6),
              Expanded(
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
              ),
            ],
          ),
          const SizedBox(height: 2),
          // Large sums shrink to the tile rather than spill out of it.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Num(
              '${quiet ? '' : (isIn ? '+' : '−')}${shekel(amount)}',
              size: 15,
              weight: FontWeight.w700,
              color: quiet ? HisbahColors.inkMuted : tone.fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// One account: what is in it now, the period's in and out, and every sale, repayment and supplier
/// payment that moved it.
class AccountDetailScreen extends ConsumerStatefulWidget {
  const AccountDetailScreen({super.key, required this.accountId, required this.title, this.initialPeriod = 'today'});

  final int accountId;
  final String title;
  final String initialPeriod;

  @override
  ConsumerState<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends ConsumerState<AccountDetailScreen> {
  late String _period = widget.initialPeriod;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final key = (widget.accountId, _period);
    final data = ref.watch(accountMovementsProvider(key));
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: data.when(
          loading: () => const LoadingView.detail(),
          error: (_, _) => ErrorView(message: t.listLoadError, onRetry: () => ref.invalidate(accountMovementsProvider(key))),
          data: (ledger) {
            final account = ledger.account;
            final (icon, color) = paymentMethodIcon(account.provider);
            return RefreshIndicator(
              onRefresh: () => ref.refresh(accountMovementsProvider(key).future),
              child: ListView(
                key: const Key('account.detail'),
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(HisbahRadius.card),
                      border: Border.all(color: color.withValues(alpha: .25)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(icon, color: color),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                paymentMethodLabel(t, account.provider),
                                style: TextStyle(fontWeight: FontWeight.w700, color: color),
                              ),
                            ),
                            Num(account.identifier, size: 13, weight: FontWeight.w400, color: HisbahColors.inkMuted),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(t.accBalanceNow, style: const TextStyle(fontSize: 14, color: HisbahColors.inkMuted)),
                        Num(
                          shekel(account.balance),
                          key: const Key('account.balance'),
                          size: 30,
                          weight: FontWeight.w800,
                          color: account.balance.isNegative ? StatusTone.error.fg : HisbahColors.ink,
                        ),
                        if (account.openingBalance.isPositive)
                          Text(
                            t.accOpening(shekel(account.openingBalance)),
                            style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AccountPeriodButtons(selected: _period, onPick: (p) => setState(() => _period = p)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: FlowFigure(label: t.accIn, amount: ledger.moneyIn, isIn: true)),
                      const SizedBox(width: 8),
                      Expanded(child: FlowFigure(label: t.accOut, amount: ledger.moneyOut, isIn: false)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (ledger.movements.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        t.accNoMovements,
                        key: const Key('account.empty'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: HisbahColors.inkMuted),
                      ),
                    )
                  else
                    LineCard(
                      child: Column(
                        children: [
                          for (final (i, move) in ledger.movements.indexed) ...[
                            if (i > 0) const Divider(height: 1, color: HisbahColors.border),
                            _MovementRow(key: Key('account.move.$i'), move: move),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MovementRow extends StatelessWidget {
  const _MovementRow({super.key, required this.move});

  final AccountMovement move;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final tone = move.isIn ? StatusTone.success : StatusTone.error;
    final title = switch (move.kind) {
      'sale' => t.accSale(move.id),
      'repayment' => t.accRepayment,
      _ => t.accSupplierPayment,
    };
    final open = switch (move.kind) {
      'sale' => () => pushScreen<void>(context, SaleDetailScreen(saleId: move.id)),
      'supplier_payment' when move.supplierId != null => () =>
          pushScreen<void>(context, SupplierScreen(supplierId: move.supplierId!, name: move.name ?? '')),
      _ => null,
    };
    return InkWell(
      onTap: open,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: tone.bg, borderRadius: BorderRadius.circular(10)),
              child: Icon(move.isIn ? Icons.south_west_rounded : Icons.north_east_rounded, size: 18, color: tone.fg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  if (move.name != null && move.name!.isNotEmpty)
                    Text(move.name!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                  Text(fullTime(move.at), style: const TextStyle(fontSize: 12, color: HisbahColors.inkMuted)),
                ],
              ),
            ),
            Num('${move.isIn ? '+' : '−'}${shekel(move.amount)}', size: 16, weight: FontWeight.w800, color: tone.fg),
          ],
        ),
      ),
    );
  }
}
