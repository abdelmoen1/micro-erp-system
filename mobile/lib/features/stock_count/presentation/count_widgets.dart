import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money/fixed_point.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../core/widgets/ltr_value.dart';
import '../../../l10n/app_localizations.dart';
import '../../sale/presentation/sale_widgets.dart';
import '../domain/stock_count.dart';

/// The open count (if any) and how long the store went without a sale: Home's card and the
/// return screen both read it.
final countStatusProvider = FutureProvider.autoDispose<CountStatus>(
  (ref) => ref.watch(stockCountRepositoryProvider).current(),
);

/// «قطعة» / «كغ» for a count line.
String countUnitWord(AppLocalizations t, ProductUnit unit) => unit == ProductUnit.kg ? t.prodPerKg : t.prodPerPiece;

/// A quantity with its unit, isolated LTR inside Arabic text.
String countQty(AppLocalizations t, Quantity q, ProductUnit unit) => '${isolateLtr(q.format(unit))} ${countUnitWord(t, unit)}';

/// The count's header: how far it got (a bar the width of the shop), and what is short and extra
/// so far at today's selling price.
class CountProgress extends StatelessWidget {
  const CountProgress({super.key, required this.summary});

  final CountSummary summary;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                t.cntProgress(summary.counted, summary.products),
                key: const Key('count.progress'),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              isolateLtr('${(summary.progress * 100).round()}%'),
              style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: summary.progress),
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeOutCubic,
            builder: (_, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 8,
              backgroundColor: HisbahColors.progressTrack,
              color: HisbahColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _Figure(
                key: const Key('count.short'),
                icon: Icons.south_rounded,
                label: t.cntShort,
                amount: summary.shortageValue,
                tone: StatusTone.debt,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Figure(
                key: const Key('count.over'),
                icon: Icons.north_rounded,
                label: t.cntOver,
                amount: summary.overageValue,
                tone: StatusTone.paid,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({super.key, required this.icon, required this.label, required this.amount, required this.tone});

  final IconData icon;
  final String label;
  final Money amount;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(color: tone.bg, borderRadius: BorderRadius.circular(14)),
    // Label over the amount: two of these share a small phone's width.
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: tone.fg),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: tone.fg)),
          ],
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Num(shekel(amount), size: 17, weight: FontWeight.w800, color: tone.fg),
        ),
      ],
    ),
  );
}
