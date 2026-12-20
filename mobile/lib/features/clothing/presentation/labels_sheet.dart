import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/session_controller.dart';
import '../../more/presentation/more_widgets.dart';
import '../../print/presentation/print_sheet.dart';
import '../../sale/presentation/sale_widgets.dart';
import '../application/label_painter.dart';

export '../application/label_painter.dart' show LabelItem;

/// «اطبع ملصقات»: how many tags of each item (as many as came in, by default), then the printer.
/// A roll printer prints them one under the other with a tear line; any other printer gets an A4
/// sheet of 24 stickers.
Future<void> openLabelPrint(BuildContext context, List<LabelItem> items) =>
    showSaleSheet<void>(context, builder: (_) => LabelsSheet(items: items));

class LabelsSheet extends ConsumerStatefulWidget {
  const LabelsSheet({super.key, required this.items});

  final List<LabelItem> items;

  @override
  ConsumerState<LabelsSheet> createState() => _LabelsSheetState();
}

class _LabelsSheetState extends ConsumerState<LabelsSheet> {
  late final List<int> _copies = [for (final item in widget.items) item.copies.clamp(0, 999)];

  int get _total => _copies.fold(0, (a, b) => a + b);

  List<LabelItem> get _chosen => [
    for (final (i, item) in widget.items.indexed)
      if (_copies[i] > 0) item.withCopies(_copies[i]),
  ];

  void _set(int i, int n) => setState(() => _copies[i] = n.clamp(0, 999));

  Future<void> _print() async {
    final t = AppLocalizations.of(context);
    final session = ref.read(sessionProvider);
    final storeName = session is SignedIn ? session.user.storeName : null;
    final items = _chosen;
    await showSaleSheet<void>(
      context,
      builder: (_) => PrintSheet.custom(
        title: t.cloLabelsTitle(_total),
        bluetooth: (service, printer, paper) async =>
            service.printImagesBluetooth(await paintLabels(items, width: paper.dots, storeName: storeName), printer, paper),
        system: (service) async => service.printPdf(t.cloLabelsJob, await labelSheetPdf(items, storeName: storeName)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return FormSheet(
      header: SheetHeader(
        title: t.cloLabelsHeader,
        subtitle: Text(t.cloLabelsNote, style: const TextStyle(color: HisbahColors.inkMuted)),
        closeLabel: t.cancel,
      ),
      action: FilledButton.icon(
        key: const Key('labels.print'),
        onPressed: _total == 0 ? null : _print,
        icon: const Icon(Icons.print_rounded),
        label: Text(t.cloLabelsPrint(_total)),
      ),
      children: [
        LineCard(
          child: Column(
            children: [
              for (final (i, item) in widget.items.indexed) ...[
                if (i > 0) const Divider(height: 1, color: HisbahColors.border),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                            Num(item.barcode, size: 12, weight: FontWeight.w400, color: HisbahColors.inkMuted),
                          ],
                        ),
                      ),
                      IconButton(
                        key: Key('labels.minus.$i'),
                        tooltip: t.cloLess,
                        onPressed: _copies[i] == 0 ? null : () => _set(i, _copies[i] - 1),
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                      ),
                      SizedBox(
                        width: 36,
                        child: Num('${_copies[i]}', size: 17, weight: FontWeight.w700),
                      ),
                      IconButton(
                        key: Key('labels.plus.$i'),
                        tooltip: t.cloMore,
                        onPressed: () => _set(i, _copies[i] + 1),
                        icon: const Icon(Icons.add_circle_outline_rounded),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
