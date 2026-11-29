import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/motion/motion.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../core/widgets/ltr_value.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/dashboard.dart' show dashboardProvider;
import '../../more/presentation/more_widgets.dart';
import '../../sale/presentation/sale_detail_screen.dart';
import '../../sale/presentation/sale_widgets.dart';
import '../domain/stock_count.dart';
import 'count_widgets.dart';

final _countDetailProvider = FutureProvider.autoDispose.family<CountState, int>(
  (ref, id) => ref.watch(stockCountRepositoryProvider).show(id),
);

/// «سكّر الجرد»: what is short and extra, what happened to the shortage (sold in the gap, or
/// lost), and which products were lost rather than sold. Closing books the gap's sale.
class CloseCountScreen extends ConsumerStatefulWidget {
  const CloseCountScreen({super.key, required this.countId});

  final int countId;

  @override
  ConsumerState<CloseCountScreen> createState() => _CloseCountScreenState();
}

class _CloseCountScreenState extends ConsumerState<CloseCountScreen> {
  CountSettlement? _settlement;
  final Set<int> _lost = {};
  bool _saving = false;
  String? _error;
  CountState? _closed;
  late final String _operation = 'count-close-${widget.countId}-${DateTime.now().microsecondsSinceEpoch}';

  /// The day the gap's sale is dated: the day before the count began.
  static DateTime? _salesDay(StockCount count) => count.createdAt?.subtract(const Duration(days: 1));

  Future<void> _close(CountState state) async {
    final t = AppLocalizations.of(context);
    final settlement = _settlement ?? _defaultSettlement(state);
    final ok = await confirmDanger(context, title: t.cntConfirmTitle, body: t.cntConfirmBody, action: t.cntCloseAction);
    if (!ok || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final closed = await ref
          .read(stockCountRepositoryProvider)
          .close(widget.countId, settlement: settlement, lossProductIds: _lost, operationId: _operation);
      if (!mounted) return;
      ref
        ..invalidate(countStatusProvider)
        ..invalidate(dashboardProvider);
      setState(() {
        _saving = false;
        _closed = closed;
      });
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = switch (failure) {
          UnexpectedFailure(code: 'STOCK_COUNT_CLOSED') => t.cntClosed,
          Forbidden() => t.prodViewOnly,
          NetworkFailure() => t.formNetwork,
          _ => failure.message ?? t.staffActionError,
        };
      });
    }
  }

  CountSettlement _defaultSettlement(CountState state) =>
      state.count.kind == CountKind.catchUp ? CountSettlement.sales : CountSettlement.loss;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final closed = _closed;
    if (closed != null) return _ClosedView(state: closed);
    final detail = ref.watch(_countDetailProvider(widget.countId));
    return Scaffold(
      appBar: AppBar(title: Text(t.cntStep4)),
      body: FadeSwitcher(
        fill: true,
        child: detail.when(
          loading: () => const LoadingView(),
          error: (_, _) => ErrorView(message: t.listLoadError, onRetry: () => ref.invalidate(_countDetailProvider(widget.countId))),
          data: (state) => _body(context, t, state),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations t, CountState state) {
    final summary = state.summary;
    final settlement = _settlement ?? _defaultSettlement(state);
    final shortages = state.shortages;
    final overages = state.overages;
    final sold = shortages.where((l) => !_lost.contains(l.productId));
    final toBook = settlement == CountSettlement.sales ? sold.fold(Money.zero, (sum, l) => sum + l.value) : Money.zero;
    final day = _salesDay(state.count);
    final uncounted = summary.products - summary.counted;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              LineCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(t.cntShortValue, style: const TextStyle(fontSize: 14, color: HisbahColors.inkMuted)),
                      const SizedBox(height: 4),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Num(
                          shekel(summary.shortageValue),
                          size: 30,
                          weight: FontWeight.w800,
                          color: summary.shortageValue.isZero ? HisbahColors.ink : StatusTone.debt.fg,
                        ),
                      ),
                      if (summary.shortageCost.isPositive)
                        Text(t.cntShortCost(isolateLtr(shekel(summary.shortageCost))), style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
                      const Divider(height: 24, color: HisbahColors.border),
                      Row(
                        children: [
                          Expanded(child: Text(t.cntOverValue, style: const TextStyle(fontSize: 14, color: HisbahColors.inkMuted))),
                          Num(shekel(summary.overageValue), size: 16, weight: FontWeight.w700, color: StatusTone.paid.fg),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (uncounted > 0) ...[
                const SizedBox(height: 12),
                ToneCard(tone: StatusTone.info, icon: Icons.info_outline_rounded, title: t.cntUncounted(uncounted)),
              ],
              if (shortages.isEmpty && overages.isEmpty) ...[
                const SizedBox(height: 12),
                ToneCard(tone: StatusTone.success, icon: Icons.task_alt_rounded, title: t.cntNoDiff),
              ],
              if (shortages.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text(t.cntHowTitle, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                OptionRow(
                  children: [
                    for (final (value, label) in [
                      (CountSettlement.sales, t.cntHowSales),
                      (CountSettlement.loss, t.cntHowLoss),
                    ])
                      OptionButton(
                        key: Key('close.settle.${value.name}'),
                        label: label,
                        height: 52,
                        showCheck: true,
                        selected: settlement == value,
                        onTap: _saving ? null : () => setState(() => _settlement = value),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                BodyText(
                  settlement == CountSettlement.sales
                      ? t.cntHowSalesBody(day == null ? '' : isolateLtr(dayMonthYear(day)))
                      : t.cntHowLossBody,
                  size: 13,
                  color: HisbahColors.inkMuted,
                ),
                const SizedBox(height: 14),
                if (settlement == CountSettlement.sales) ...[
                  Text(t.cntLinesHint, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
                  const SizedBox(height: 8),
                ],
                LineCard(
                  child: Column(
                    children: [
                      for (var i = 0; i < shortages.length; i++) ...[
                        if (i > 0) const Divider(height: 1, color: HisbahColors.border),
                        _ShortLine(
                          line: shortages[i],
                          lost: settlement == CountSettlement.loss || _lost.contains(shortages[i].productId),
                          onToggle: settlement == CountSettlement.sales && !_saving
                              ? () => setState(() {
                                  final id = shortages[i].productId;
                                  if (!_lost.remove(id)) _lost.add(id);
                                })
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              if (overages.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text(t.cntOverTitle, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                BodyText(t.cntOverHelp, size: 13, color: HisbahColors.inkMuted),
                const SizedBox(height: 8),
                LineCard(
                  child: Column(
                    children: [
                      for (var i = 0; i < overages.length; i++) ...[
                        if (i > 0) const Divider(height: 1, color: HisbahColors.border),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              Expanded(child: Text(overages[i].name, style: const TextStyle(fontWeight: FontWeight.w600))),
                              Text(
                                t.cntRowOver(countQty(t, overages[i].moved, overages[i].unit)),
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: StatusTone.paid.fg),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 14),
                ToneCard(tone: StatusTone.error, icon: Icons.error_outline_rounded, title: _error!, alert: true),
              ],
            ],
          ),
        ),
        ActionBar(
          bottomInset: MediaQuery.paddingOf(context).bottom,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (toBook.isPositive)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    t.cntToBook(isolateLtr(shekel(toBook))),
                    key: const Key('close.toBook'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              FilledButton(
                key: const Key('close.save'),
                onPressed: _saving ? null : () => _close(state),
                child: BusyLabel(busy: _saving, label: t.cntCloseAction),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One shortage: what went, its value, and whether it was sold or lost (a tap switches).
class _ShortLine extends StatelessWidget {
  const _ShortLine({required this.line, required this.lost, this.onToggle});

  final CountLine line;
  final bool lost;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final tone = lost ? StatusTone.voided : StatusTone.debt;
    return InkWell(
      key: Key('close.line.${line.productId}'),
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                    '${t.cntRowShort(countQty(t, line.moved, line.unit))} · ${isolateLtr(shekel(line.value))}',
                    style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted),
                  ),
                ],
              ),
            ),
            Semantics(
              button: onToggle != null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: tone.bg,
                  borderRadius: BorderRadius.circular(HisbahRadius.chip),
                  border: Border.all(color: tone.line),
                ),
                child: Text(
                  lost ? t.cntLineLost : t.cntLineSold,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tone.fg),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// After closing: what was booked, and the gap's invoice one tap away.
class _ClosedView extends StatelessWidget {
  const _ClosedView({required this.state});

  final CountState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final count = state.count;
    final invoiceId = count.invoiceId;
    return Scaffold(
      appBar: AppBar(title: Text(t.cntDoneTitle), automaticallyImplyLeading: false),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: SuccessMark(color: StatusTone.success.fg, size: 64)),
            const SizedBox(height: 20),
            Text(t.cntDoneTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            BodyText(
              invoiceId != null && count.soldValue != null
                  ? t.cntDoneSales(invoiceId, isolateLtr(shekel(count.soldValue!)))
                  : t.cntDoneLoss,
              color: HisbahColors.inkMuted,
            ),
            const Spacer(),
            if (invoiceId != null) ...[
              OutlinedButton(
                key: const Key('closed.invoice'),
                onPressed: () => pushScreen<void>(context, SaleDetailScreen(saleId: invoiceId)),
                child: Text(t.cntOpenInvoice),
              ),
              const SizedBox(height: 10),
            ],
            FilledButton(
              key: const Key('closed.finish'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(t.cntFinish),
            ),
          ],
        ),
      ),
    );
  }
}
