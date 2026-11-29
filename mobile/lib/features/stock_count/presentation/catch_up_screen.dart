import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/motion/motion.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../core/widgets/ltr_value.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/session_controller.dart';
import '../../customers/presentation/customers_screen.dart';
import '../../goods/presentation/goods_flow.dart' show openGoodsFlow;
import '../../more/presentation/more_widgets.dart';
import '../../sale/presentation/sale_widgets.dart';
import '../domain/stock_count.dart';
import 'close_count_screen.dart';
import 'count_screen.dart';
import 'count_widgets.dart';

/// Opens the way back (or the open count) over the tabs.
Future<void> openCatchUp(BuildContext context) => pushScreen<void>(context, const CatchUpScreen());

/// «الرجوع بعد انقطاع»: a store that sold for weeks without the app puts it right in order —
/// the goods that came in, the shelf count, the debts notebook, then the gap's sales. A routine
/// count shows only the count and its close. The shop keeps selling throughout.
class CatchUpScreen extends ConsumerStatefulWidget {
  const CatchUpScreen({super.key});

  @override
  ConsumerState<CatchUpScreen> createState() => _CatchUpScreenState();
}

class _CatchUpScreenState extends ConsumerState<CatchUpScreen> {
  bool _busy = false;
  String? _error;
  String _startOperation = 'count-start-${DateTime.now().microsecondsSinceEpoch}';

  Future<void> _run(Future<void> Function() action) async {
    final t = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      _error = switch (failure) {
        // Another phone started it first: show that one.
        UnexpectedFailure(code: 'STOCK_COUNT_OPEN') => null,
        UnexpectedFailure(code: 'STOCK_COUNT_CLOSED') => t.cntClosed,
        Forbidden() => t.prodViewOnly,
        NetworkFailure() => t.formNetwork,
        _ => failure.message ?? t.staffActionError,
      };
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        ref.invalidate(countStatusProvider);
      }
    }
  }

  Future<void> _start(CountKind kind) => _run(() async {
    final started = await ref.read(stockCountRepositoryProvider).start(kind, operationId: _startOperation);
    _startOperation = 'count-start-${DateTime.now().microsecondsSinceEpoch}';
    // A routine count has nothing before the shelves: straight to counting.
    if (kind == CountKind.routine && mounted) await _openCount(started);
  });

  Future<void> _check(StockCount count, {bool? goods, bool? debts}) =>
      _run(() => ref.read(stockCountRepositoryProvider).check(count.id, goodsDone: goods, debtsDone: debts));

  Future<void> _openCount(CountState state) async {
    // Goods first, or they would be counted twice (on the shelf, then by the invoice).
    if (state.count.kind == CountKind.catchUp && !state.count.goodsDone && state.summary.counted == 0) {
      final t = AppLocalizations.of(context);
      final go = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t.cntStep1),
          content: Text(t.cntGoodsFirst),
          actions: [
            TextButton(
              key: const Key('catchUp.goodsFirst.record'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(t.cntStep1Action),
            ),
            TextButton(
              key: const Key('catchUp.goodsFirst.count'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(t.cntGoodsNone),
            ),
          ],
        ),
      );
      if (!mounted || go == null) return;
      if (!go) return _recordGoods(state.count);
      await _check(state.count, goods: true);
      if (!mounted) return;
    }
    await pushScreen<void>(context, CountScreen(countId: state.count.id, summary: state.summary));
    if (mounted) ref.invalidate(countStatusProvider);
  }

  Future<void> _recordGoods(StockCount count) async {
    await openGoodsFlow(context);
    if (mounted) ref.invalidate(countStatusProvider);
  }

  Future<void> _openClose(CountState state) async {
    final done = await pushScreen<bool>(context, CloseCountScreen(countId: state.count.id));
    if (!mounted) return;
    ref.invalidate(countStatusProvider);
    if (done ?? false) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final status = ref.watch(countStatusProvider);
    final open = status.value?.open;
    return Scaffold(
      appBar: AppBar(title: Text(open?.count.kind == CountKind.routine ? t.cntMoreTitle : t.cntTitle)),
      body: FadeSwitcher(
        fill: true,
        child: switch (status) {
          AsyncValue(:final value?) => ListView(
            key: ValueKey('catchUp.${value.open?.count.id ?? 'intro'}'),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              if (_error != null) ...[
                ToneCard(tone: StatusTone.error, icon: Icons.error_outline_rounded, title: _error!, alert: true),
                const SizedBox(height: 14),
              ],
              if (value.open case final state?) ..._steps(context, t, state) else ..._intro(t, value),
            ],
          ),
          AsyncValue(error: _?) => ErrorView(message: t.listLoadError, onRetry: () => ref.invalidate(countStatusProvider)),
          _ => const LoadingView(),
        },
      ),
    );
  }

  List<Widget> _intro(AppLocalizations t, CountStatus status) {
    final since = status.lastSaleAt;
    return [
      Text(t.cntIntroTitle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.35)),
      const SizedBox(height: 8),
      BodyText(t.cntIntroBody, color: HisbahColors.inkMuted),
      if (status.idleDays != null && since != null && status.idleDays! > 0) ...[
        const SizedBox(height: 12),
        ToneCard(
          tone: StatusTone.warning,
          icon: Icons.history_rounded,
          title: t.cntIdle(status.idleDays!, isolateLtr(dayMonthYear(since))),
        ),
      ],
      const SizedBox(height: 20),
      for (final (i, (title, body)) in [
        (t.cntStep1, t.cntStep1Body),
        (t.cntStep2, t.cntStep2Body),
        (t.cntStep3, t.cntStep3Body),
        (t.cntStep4, t.cntStep4Body),
      ].indexed)
        _Step(number: i + 1, title: title, body: body, last: i == 3),
      const SizedBox(height: 8),
      FilledButton(
        key: const Key('catchUp.start'),
        onPressed: _busy ? null : () => _start(CountKind.catchUp),
        child: BusyLabel(busy: _busy, label: t.cntStart),
      ),
      const SizedBox(height: 6),
      TextButton(
        key: const Key('catchUp.routine'),
        onPressed: _busy ? null : () => _start(CountKind.routine),
        child: Text(t.cntStartRoutine),
      ),
    ];
  }

  List<Widget> _steps(BuildContext context, AppLocalizations t, CountState state) {
    final count = state.count;
    final summary = state.summary;
    final catchUp = count.kind == CountKind.catchUp;
    final counted = summary.counted > 0;
    final steps = <Widget>[
      if (catchUp)
        _Step(
          key: const Key('catchUp.step.goods'),
          number: 1,
          title: t.cntStep1,
          body: t.cntStep1Body,
          done: count.goodsDone,
          active: !count.goodsDone,
          actions: [
            OutlinedButton.icon(
              key: const Key('catchUp.goods'),
              onPressed: _busy ? null : () => _recordGoods(count),
              icon: const Icon(Icons.local_shipping_outlined, size: 18),
              label: Text(t.cntStep1Action),
            ),
            _DoneToggle(
              key: const Key('catchUp.goodsDone'),
              done: count.goodsDone,
              onChanged: _busy ? null : (v) => _check(count, goods: v),
            ),
          ],
        ),
      _Step(
        key: const Key('catchUp.step.count'),
        number: catchUp ? 2 : 1,
        title: t.cntStep2,
        body: counted ? null : t.cntStep2Body,
        active: !catchUp || count.goodsDone,
        actions: [
          if (counted) CountProgress(summary: summary),
          FilledButton.icon(
            key: const Key('catchUp.count'),
            onPressed: _busy ? null : () => _openCount(state),
            icon: const Icon(Icons.fact_check_outlined, size: 18),
            label: Text(counted ? t.cntStep2Action : t.cntStep2Start),
          ),
        ],
      ),
      if (catchUp)
        _Step(
          key: const Key('catchUp.step.debts'),
          number: 3,
          title: t.cntStep3,
          body: t.cntStep3Body,
          done: count.debtsDone,
          active: counted && !count.debtsDone,
          actions: [
            OutlinedButton.icon(
              key: const Key('catchUp.customers'),
              onPressed: _busy ? null : () => pushScreen<void>(context, const CustomersScreen()),
              icon: const Icon(Icons.group_outlined, size: 18),
              label: Text(t.cntStep3Action),
            ),
            _DoneToggle(
              key: const Key('catchUp.debtsDone'),
              done: count.debtsDone,
              onChanged: _busy ? null : (v) => _check(count, debts: v),
            ),
          ],
        ),
      _Step(
        key: const Key('catchUp.step.close'),
        number: catchUp ? 4 : 2,
        title: t.cntStep4,
        body: t.cntStep4Body,
        active: counted,
        last: true,
        actions: [
          OutlinedButton(
            key: const Key('catchUp.close'),
            onPressed: _busy ? null : () => _openClose(state),
            child: Text(t.cntStep4Action),
          ),
        ],
      ),
    ];
    return steps;
  }
}

/// One step of the way back: its number on a line down the page (it is an order to follow), its
/// title, what to do, and the step's own buttons.
class _Step extends StatelessWidget {
  const _Step({
    super.key,
    required this.number,
    required this.title,
    this.body,
    this.done = false,
    this.active = false,
    this.last = false,
    this.actions = const [],
  });

  final int number;
  final String title;
  final String? body;
  final bool done;
  final bool active;
  final bool last;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? HisbahColors.primaryTint : (active ? HisbahColors.primary : HisbahColors.surface),
                border: done || active ? null : Border.all(color: HisbahColors.borderStrong, width: 2),
              ),
              child: done
                  ? const Icon(Icons.check_rounded, size: 18, color: HisbahColors.primary)
                  : Text(
                      '$number',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: active ? HisbahColors.onPrimary : HisbahColors.inkMuted,
                      ),
                    ),
            ),
            if (!last)
              Expanded(
                child: Container(
                  width: 2,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: done ? HisbahColors.primary : HisbahColors.progressTrack,
                ),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 16 : 24, top: 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: done ? HisbahColors.inkMuted : HisbahColors.ink,
                  ),
                ),
                if (body != null && !done) ...[
                  const SizedBox(height: 4),
                  BodyText(body!, size: 14, color: HisbahColors.inkMuted),
                ],
                for (final action in actions) ...[const SizedBox(height: 10), action],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// «خلصت» / «تمّت · رجّعها»: the step's own mark, kept on the server for every phone.
class _DoneToggle extends StatelessWidget {
  const _DoneToggle({super.key, required this.done, required this.onChanged});

  final bool done;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (!done) {
      return TextButton.icon(
        onPressed: onChanged == null ? null : () => onChanged!(true),
        icon: const Icon(Icons.check_rounded, size: 18),
        label: Text(t.cntMarkDone),
      );
    }
    return Row(
      children: [
        Icon(Icons.task_alt_rounded, size: 18, color: StatusTone.success.fg),
        const SizedBox(width: 6),
        Text(t.cntStepDone, style: TextStyle(fontWeight: FontWeight.w700, color: StatusTone.success.fg)),
        const Spacer(),
        TextButton(onPressed: onChanged == null ? null : () => onChanged!(false), child: Text(t.cntUndo)),
      ],
    );
  }
}

/// Home's card for owners and managers: an open count to finish, or — after a week and more
/// without a sale — the way back. Nothing otherwise (and nothing when the server cannot say).
class CountHomeCard extends ConsumerWidget {
  const CountHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    if (session is! SignedIn || !session.user.canOverride) return const SizedBox.shrink();
    final status = ref.watch(countStatusProvider).value;
    final open = status?.open;
    final (String title, String body)? text = open != null
        ? (t.cntHomeOpen, t.cntProgress(open.summary.counted, open.summary.products))
        : status != null && status.suggestCatchUp && status.idleDays != null
        ? (t.cntHomeIdle(status.idleDays!), t.cntHomeIdleSub)
        : null;
    if (text == null) return const SizedBox.shrink();
    final tone = open != null ? StatusTone.info : StatusTone.warning;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GrowIn(
        child: Material(
          color: tone.bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(HisbahRadius.card),
            side: BorderSide(color: tone.line),
          ),
          child: InkWell(
            key: const Key('home.count'),
            borderRadius: BorderRadius.circular(HisbahRadius.card),
            onTap: () => unawaited(openCatchUp(context)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              child: Row(
                children: [
                  Icon(open != null ? Icons.fact_check_outlined : Icons.history_rounded, color: tone.fg),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(text.$1, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: tone.fg)),
                        Text(text.$2, style: const TextStyle(fontSize: 13, color: HisbahColors.ink)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_left_rounded, color: tone.fg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
