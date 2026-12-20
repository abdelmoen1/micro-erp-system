import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money/fixed_point.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../products/presentation/product_detail_screen.dart' show openProduct;
import '../../sale/presentation/sale_widgets.dart';
import '../data/clothing_repository.dart';
import '../domain/clothing.dart';

final _reportProvider = FutureProvider.autoDispose.family<ClothingReport, int>(
  (ref, slowDays) => ref.watch(clothingRepositoryProvider).report(slowDays: slowDays),
);

/// «تقرير الملابس»: what to do about the stock. Models that stopped selling (money tied up at
/// cost, the candidates for a sale), models with sizes sold out while they still sell (what to
/// re-order), and what sold best in the last 30 days by size.
class ClothingReportScreen extends ConsumerStatefulWidget {
  const ClothingReportScreen({super.key});

  @override
  ConsumerState<ClothingReportScreen> createState() => _ClothingReportScreenState();
}

class _ClothingReportScreenState extends ConsumerState<ClothingReportScreen> {
  int _days = 60;

  Future<void> _open(int groupId) async {
    if (await openProduct(context, groupId)) ref.invalidate(_reportProvider(_days));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final report = ref.watch(_reportProvider(_days));
    return Scaffold(
      appBar: AppBar(title: Text(t.cloReportTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(_reportProvider(_days).future),
        child: ListView(
          key: const Key('clothingReport.list'),
          padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + MediaQuery.paddingOf(context).bottom),
          children: [
            ...report.when(
              loading: () => [const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))],
              error: (_, _) => [
                ToneCard(tone: StatusTone.error, icon: Icons.wifi_off_rounded, title: t.cloNeedsInternet, alert: true),
              ],
              data: (r) => [
                // ---- slow ----
                GroupLabel(t.cloSlowTitle),
                const SizedBox(height: 4),
                Text(t.cloSlowNote, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final days in const [30, 60, 90])
                      ChoiceChip(
                        label: Text(t.cloDaysNoSale(days)),
                        selected: _days == days,
                        onSelected: (_) => setState(() => _days = days),
                        selectedColor: HisbahColors.primaryTint,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (r.slow.isEmpty)
                  _Empty(text: t.cloSlowEmpty(r.slowDays))
                else ...[
                  LineCard(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(child: Text(t.cloSlowTied(r.slow.length), style: const TextStyle(fontSize: 15))),
                          Num(shekel(Money.parse(r.slowCostValue)), size: 22, weight: FontWeight.w700, color: StatusTone.warning.fg),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final m in r.slow)
                    _ModelRow(
                      model: m,
                      onTap: () => _open(m.groupId),
                      detail: t.cloSlowRow(m.pieces, m.days ?? 0),
                      trailing: m.costValue == null ? null : Num(shekel(Money.parse(m.costValue!)), size: 14, weight: FontWeight.w700),
                    ),
                ],
                const SizedBox(height: 24),

                // ---- broken sizes ----
                GroupLabel(t.cloBrokenTitle),
                const SizedBox(height: 4),
                Text(t.cloBrokenNote, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
                const SizedBox(height: 10),
                if (r.broken.isEmpty)
                  _Empty(text: t.cloBrokenEmpty)
                else
                  for (final m in r.broken)
                    _ModelRow(
                      model: m,
                      onTap: () => _open(m.groupId),
                      detail: t.cloSoldIn30(m.sold ?? 0),
                      below: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final label in m.out)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: StatusTone.error.bg,
                                borderRadius: BorderRadius.circular(HisbahRadius.chip),
                              ),
                              child: Text(t.cloOutLabel(label), style: TextStyle(fontSize: 13, color: StatusTone.error.fg, fontWeight: FontWeight.w600)),
                            ),
                        ],
                      ),
                    ),
                const SizedBox(height: 24),

                // ---- best sellers ----
                GroupLabel(t.cloTopTitle),
                const SizedBox(height: 10),
                if (r.top.isEmpty)
                  _Empty(text: t.cloTopEmpty)
                else
                  for (final m in r.top)
                    _ModelRow(
                      model: m,
                      onTap: () => _open(m.groupId),
                      detail: t.cloSoldIn30(m.sold ?? 0),
                      below: _SizeBars(sizes: m.sizes),
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ModelRow extends StatelessWidget {
  const _ModelRow({required this.model, required this.onTap, required this.detail, this.trailing, this.below});

  final ReportModel model;
  final VoidCallback onTap;
  final String detail;
  final Widget? trailing;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LineCard(
        child: InkWell(
          key: Key('clothingReport.model.${model.groupId}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(model.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                              if (model.onSale)
                                Text(t.cloOnSale, style: TextStyle(fontSize: 12, color: StatusTone.warning.fg, fontWeight: FontWeight.w600)),
                            ],
                          ),
                          Text(
                            [if (model.category != null) model.category!, detail].join(' · '),
                            style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted),
                          ),
                        ],
                      ),
                    ),
                    ?trailing,
                  ],
                ),
                if (below != null) ...[const SizedBox(height: 10), below!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pieces sold by size as plain bars, longest first.
class _SizeBars extends StatelessWidget {
  const _SizeBars({required this.sizes});

  final List<(String, int)> sizes;

  @override
  Widget build(BuildContext context) {
    final most = sizes.isEmpty ? 1 : sizes.first.$2;
    return Column(
      children: [
        for (final (size, sold) in sizes.take(6))
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                SizedBox(width: 56, child: Text(size, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, box) => Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        height: 10,
                        width: box.maxWidth * sold / most,
                        decoration: BoxDecoration(color: HisbahColors.primary, borderRadius: BorderRadius.circular(5)),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 36, child: Num('$sold', size: 13)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(text, style: const TextStyle(color: HisbahColors.inkMuted)),
  );
}
