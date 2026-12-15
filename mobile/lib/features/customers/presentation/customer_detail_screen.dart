import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/motion/motion.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../core/widgets/ltr_value.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/api/api_failure.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/presentation/subscription_expired_screen.dart' show externalLinkLauncherProvider;
import '../../guest/guest_mode.dart' show isGuest;
import '../../more/presentation/more_widgets.dart' show showNote;
import '../../sale/presentation/sale_detail_screen.dart';
import '../../sale/presentation/sale_widgets.dart';
import '../domain/customer.dart';
import '../domain/ledger.dart';
import '../domain/statement_link.dart';
import 'legacy_debt_screen.dart';
import 'record_payment_screen.dart';

/// Everything M-08 shows, loaded together so the numbers agree.
class CustomerLedger {
  const CustomerLedger({required this.summary, required this.debts, required this.payments});

  final CustomerSummary summary;
  final List<OpenDebt> debts;
  final List<PaymentRow> payments;
}

final customerLedgerProvider = FutureProvider.autoDispose.family<CustomerLedger, int>((ref, id) async {
  final repository = ref.watch(customerRepositoryProvider);
  final results = await Future.wait([repository.summary(id), repository.openDebts(id), repository.payments(id)]);
  return CustomerLedger(
    summary: results[0] as CustomerSummary,
    debts: results[1] as List<OpenDebt>,
    payments: results[2] as List<PaymentRow>,
  );
});

/// SCR-M-08 · customer detail: remaining, overdue, open debts and the latest payments (US-0705).
class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({super.key, required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final ledger = ref.watch(customerLedgerProvider(customer.id));
    final session = ref.watch(sessionProvider);
    // Renewing or stopping the statement link: owner / manager, never in a guest's sample shop.
    final canManageLink = session is SignedIn && session.user.canOverride && !isGuest(ref);

    return Scaffold(
      appBar: AppBar(
        title: Text(customer.name),
        actions: [
          if (canManageLink)
            PopupMenuButton<_LinkAction>(
              key: const Key('customer.statementMenu'),
              tooltip: t.custStatementMenu,
              icon: const Icon(Icons.link_rounded),
              onSelected: (action) => _manageLink(context, ref, action),
              itemBuilder: (_) => [
                PopupMenuItem(key: const Key('customer.statementRenew'), value: _LinkAction.renew, child: Text(t.custStatementRenew)),
                PopupMenuItem(key: const Key('customer.statementStop'), value: _LinkAction.stop, child: Text(t.custStatementStop)),
              ],
            ),
        ],
      ),
      body: FadeSwitcher(fill: true, child: ledger.when(
        loading: () => const LoadingView.detail(),
        error: (_, _) =>
            ErrorView(message: t.custDetailError, onRetry: () => ref.invalidate(customerLedgerProvider(customer.id))),
        data: (data) => RefreshIndicator(
          onRefresh: () => ref.refresh(customerLedgerProvider(customer.id).future),
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom),
            children: [
              if (!customer.isActive) ...[
                ToneCard(tone: StatusTone.voided, icon: Icons.block_rounded, title: t.custInactiveNote),
                const SizedBox(height: 12),
              ],
              _BalanceCard(customer: customer, summary: data.summary),
              const SizedBox(height: 18),
              GroupLabel(t.custOpenDebts),
              const SizedBox(height: 8),
              if (data.debts.isEmpty)
                Text(t.custNoOpenDebts, style: const TextStyle(color: HisbahColors.inkMuted))
              else
                LineCard(
                  child: Column(
                    children: [
                      for (var i = 0; i < data.debts.length; i++) ...[
                        if (i > 0) const Divider(height: 1, color: HisbahColors.border),
                        // After the trial the sale screens are locked: the row shows, it does not open.
                        _DebtRow(
                          debt: data.debts[i],
                          canOpenSale: !(session is SignedIn && session.user.notebookOnly),
                        ),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              GroupLabel(t.custRecentPayments),
              const SizedBox(height: 8),
              if (data.payments.isEmpty)
                Text(t.custNoPayments, style: const TextStyle(color: HisbahColors.inkMuted))
              else
                LineCard(
                  child: Column(
                    children: [
                      for (var i = 0; i < data.payments.length; i++) ...[
                        if (i > 0) const Divider(height: 1, color: HisbahColors.border),
                        _PaymentRow(payment: data.payments[i]),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      )),
    );
  }

  /// Renew (the old link stops at once) or stop the statement link, after a confirmation.
  Future<void> _manageLink(BuildContext context, WidgetRef ref, _LinkAction action) async {
    final t = AppLocalizations.of(context);
    final renew = action == _LinkAction.renew;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(renew ? t.custStatementRenew : t.custStatementStop),
        content: Text(renew ? t.custStatementRenewBody : t.custStatementStopBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(t.cancel)),
          FilledButton(
            key: const Key('customer.statementConfirm'),
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            child: Text(renew ? t.custStatementRenew : t.custStatementStop),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final repository = ref.read(customerRepositoryProvider);
    try {
      if (renew) {
        await repository.statementLink(customer.id, renew: true);
      } else {
        await repository.stopStatementLink(customer.id);
      }
      if (context.mounted) showNote(context, renew ? t.custStatementRenewed : t.custStatementStopped);
    } on ApiFailure catch (failure) {
      if (context.mounted) showNote(context, _statementError(t, failure));
    }
  }
}

enum _LinkAction { renew, stop }

String _statementError(AppLocalizations t, ApiFailure failure) => switch (failure) {
  NetworkFailure() => t.networkError,
  _ => failure.message ?? t.custStatementError,
};

enum _Channel { sms, whatsapp }

/// «إرسال الكشف برسالة SMS» (owner's choice, 2026-12-14), with WhatsApp kept as a second way: opens
/// the phone's messages app (or WhatsApp) with a short message, the total and the statement link
/// typed in for the customer's number. Nothing is sent from the app: the owner presses Send. The
/// link is the customer's permanent one, so sending again sends the same link.
class _StatementWhatsappButton extends ConsumerStatefulWidget {
  const _StatementWhatsappButton({required this.customer});

  final Customer customer;

  @override
  ConsumerState<_StatementWhatsappButton> createState() => _StatementWhatsappButtonState();
}

class _StatementWhatsappButtonState extends ConsumerState<_StatementWhatsappButton> {
  _Channel? _busy;
  String? _problem;

  Future<void> _send(_Channel channel) async {
    final t = AppLocalizations.of(context);
    final session = ref.read(sessionProvider);
    final store = session is SignedIn ? session.user.storeName : '';
    setState(() {
      _busy = channel;
      _problem = null;
    });
    String? problem;
    try {
      final link = await ref.read(customerRepositoryProvider).statementLink(widget.customer.id);
      final url = link.url;
      if (url == null) {
        problem = t.custStatementError;
      } else {
        final total = plainAmount(link.totalDue);
        final sms = channel == _Channel.sms;
        final uri = sms
            ? smsUri(phone: link.smsPhone, text: t.custStatementSmsText(widget.customer.name, store, total, url))
            : whatsappUri(phone: link.whatsappPhone, text: t.custStatementWhatsappText(widget.customer.name, store, total, url));
        var opened = false;
        try {
          opened = await ref.read(externalLinkLauncherProvider)(uri);
        } on Object {
          opened = false;
        }
        final phone = sms ? link.smsPhone : link.whatsappPhone;
        problem = !opened
            ? (sms ? t.custStatementSmsFailed : t.custStatementOpenFailed)
            : phone == null
            ? (sms ? t.custStatementSmsNoPhone : t.custStatementNoPhone)
            : null;
      }
    } on ApiFailure catch (failure) {
      problem = _statementError(t, failure);
    }
    if (mounted) {
      setState(() {
        _busy = null;
        _problem = problem;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    const spinner = SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          key: const Key('customer.sms'),
          onPressed: _busy != null ? null : () => _send(_Channel.sms),
          icon: _busy == _Channel.sms ? spinner : const Icon(Icons.sms_outlined),
          label: Text(_busy == _Channel.sms ? t.custStatementPreparing : t.custStatementSendSms),
        ),
        TextButton.icon(
          key: const Key('customer.whatsapp'),
          onPressed: _busy != null ? null : () => _send(_Channel.whatsapp),
          icon: _busy == _Channel.whatsapp ? spinner : const Icon(Icons.chat_outlined, size: 18),
          label: Text(_busy == _Channel.whatsapp ? t.custStatementPreparing : t.custStatementSendWhatsapp),
        ),
        Text(
          _problem ?? t.custStatementSmsHint,
          key: const Key('customer.whatsappNote'),
          style: TextStyle(fontSize: 12, color: _problem == null ? HisbahColors.inkMuted : StatusTone.error.fg),
        ),
      ],
    );
  }
}

class _BalanceCard extends ConsumerWidget {
  const _BalanceCard({required this.customer, required this.summary});

  final Customer customer;
  final CustomerSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final limit = summary.creditLimit;
    final session = ref.watch(sessionProvider);
    final canRecordOld = session is SignedIn && session.user.canOverride && customer.isActive;
    // Paid beyond their debts: the card shows what the shop holds for them instead of «owes 0».
    final holdsCredit = summary.credit.isPositive && !summary.remaining.isPositive;
    return LineCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              holdsCredit ? t.custCreditTitle : t.custRemaining,
              style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted, fontWeight: FontWeight.w600),
            ),
            MoneyText(
              (holdsCredit ? summary.credit : summary.remaining).toApi(),
              key: const Key('customer.balance'),
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: holdsCredit ? StatusTone.success.fg : StatusTone.debt.fg,
              ),
            ),
            if (holdsCredit)
              Text(t.custCreditHint, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (summary.overdue.isPositive)
                  _Chip(text: t.custOverdueAmount(formatShekel(summary.overdue.toApi())), tone: StatusTone.error),
                if (summary.credit.isPositive && !holdsCredit)
                  _Chip(text: t.custCreditChip(formatShekel(summary.credit.toApi())), tone: StatusTone.success),
                _Chip(
                  text: limit == null ? t.custNoLimit : t.custLimit(formatShekel(limit.toApi())),
                  tone: StatusTone.neutral,
                ),
                _Chip(text: customer.phoneDisplay, tone: StatusTone.neutral),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('customer.pay'),
              // Always open: a customer who owes nothing may still leave money as credit.
              onPressed: () async {
                final paid = await Navigator.of(context, rootNavigator: true).push<bool>(
                  MaterialPageRoute(
                    builder: (_) =>
                        RecordPaymentScreen(customer: customer, remaining: summary.remaining, credit: summary.credit),
                  ),
                );
                if (paid == true) ref.invalidate(customerLedgerProvider(customer.id));
              },
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(HisbahSize.button)),
              child: Text(t.custRecordPayment),
            ),
            // A guest's sample customers may carry real people's numbers: no WhatsApp there.
            if (summary.remaining.isPositive && !isGuest(ref)) ...[
              const SizedBox(height: 8),
              _StatementWhatsappButton(customer: customer),
            ],
            if (canRecordOld) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('customer.legacyDebt'),
                onPressed: () async {
                  if (await openLegacyDebt(context, customer: customer)) {
                    ref.invalidate(customerLedgerProvider(customer.id));
                  }
                },
                icon: const Icon(Icons.history_edu_rounded),
                label: Text(t.legacyAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.tone});

  final String text;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    decoration: BoxDecoration(color: tone.bg, borderRadius: BorderRadius.circular(999)),
    child: Text(
      text,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tone.fg),
    ),
  );
}

final _date = DateFormat('dd/MM/yyyy', 'en');
final _dateTime = DateFormat('dd/MM · HH:mm', 'en');

class _DebtRow extends StatelessWidget {
  const _DebtRow({required this.debt, this.canOpenSale = true});

  final OpenDebt debt;
  final bool canOpenSale;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final overdue = debt.isOverdue(DateTime.now());
    final due = debt.dueDate;
    // A sale's debt opens that invoice in full; an opening debt has no lines to show.
    final invoiceId = debt.isOpening || !canOpenSale ? null : debt.invoiceId;
    return InkWell(
      key: Key('customer.debt.${debt.id}'),
      onTap: invoiceId == null
          ? null
          : () => Navigator.of(
              context,
              rootNavigator: true,
            ).push(MaterialPageRoute<void>(builder: (_) => SaleDetailScreen(saleId: invoiceId))),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(12, 12, invoiceId == null ? 12 : 4, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    debt.isOpening ? t.custDebtOpening : t.custDebtSale(debt.invoiceId ?? 0),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    [
                      if (debt.originatedOn != null) t.legacySince(isolateLtr(_date.format(debt.originatedOn!))),
                      due == null ? t.custNoDue : t.custDue(isolateLtr(_date.format(due))),
                    ].join(' · '),
                    style: const TextStyle(fontSize: 12, color: HisbahColors.inkMuted),
                  ),
                  if (debt.note != null)
                    Text(
                      debt.note!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: HisbahColors.inkSubtle),
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                MoneyText(debt.remaining.toApi(), style: const TextStyle(fontWeight: FontWeight.w700)),
                _Chip(
                  text: overdue ? t.custOverdue : t.custStatusOpen,
                  tone: overdue ? StatusTone.error : StatusTone.neutral,
                ),
              ],
            ),
            if (invoiceId != null) const Icon(Icons.chevron_left_rounded, color: HisbahColors.inkMuted),
          ],
        ),
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment});

  final PaymentRow payment;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final at = payment.paidAt;
    return Opacity(
      opacity: payment.reversed ? 0.7 : 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LtrValue(
                    at == null ? '—' : _dateTime.format(at),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    payment.reversed
                        ? t.custReversed
                        : [payment.by, methodLabel(t, payment.method)].whereType<String>().join(' · '),
                    style: const TextStyle(fontSize: 12, color: HisbahColors.inkMuted),
                  ),
                ],
              ),
            ),
            MoneyText(
              payment.amount.toApi(),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: StatusTone.success.fg,
                decoration: payment.reversed ? TextDecoration.lineThrough : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
