import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/motion/motion.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../more/presentation/more_widgets.dart';
import '../../products/domain/product.dart';
import '../../sale/presentation/sale_widgets.dart';
import '../../scanner/presentation/scanner_screen.dart' show scanProductCode;
import '../domain/stock_count.dart';
import 'count_widgets.dart';

/// «جرد الرفوف»: the store's products, not counted yet / counted / changed. A tap (or a scan)
/// opens the shelf sheet; each count sets the product's stock at once, so selling goes on.
class CountScreen extends ConsumerStatefulWidget {
  const CountScreen({super.key, required this.countId, required this.summary});

  final int countId;
  final CountSummary summary;

  @override
  ConsumerState<CountScreen> createState() => _CountScreenState();
}

class _CountScreenState extends ConsumerState<CountScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  Timer? _debounce;
  late CountSummary _summary = widget.summary;
  CountFilter _filter = CountFilter.pending;
  List<CountRow> _rows = const [];
  CountPage? _page;
  bool _loading = true;
  bool _loadingMore = false;
  bool _failed = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    unawaited(_load());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 400 && !_loadingMore && (_page?.hasMore ?? false)) unawaited(_loadMore());
  }

  Future<void> _load() async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await ref.read(stockCountRepositoryProvider).products(widget.countId, filter: _filter, search: _search.text);
      if (!mounted || generation != _generation) return;
      setState(() {
        _page = page;
        _rows = page.rows;
        _loading = false;
      });
    } on ApiFailure {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<void> _loadMore() async {
    final page = _page;
    if (page == null) return;
    final generation = _generation;
    setState(() => _loadingMore = true);
    try {
      final next = await ref
          .read(stockCountRepositoryProvider)
          .products(widget.countId, filter: _filter, search: _search.text, page: page.page + 1);
      if (!mounted || generation != _generation) return;
      setState(() {
        _page = next;
        _rows = [..._rows, ...next.rows];
      });
    } on ApiFailure {
      // The next scroll asks again.
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _load);
  }

  void _setFilter(CountFilter filter) {
    if (filter == _filter) return;
    setState(() => _filter = filter);
    unawaited(_load());
  }

  /// A scanned code: the product it names opens at once; otherwise the list shows the search.
  Future<void> _scan() async {
    final code = await scanProductCode(context);
    if (code == null || !mounted) return;
    _search.text = code;
    setState(() => _filter = CountFilter.pending);
    try {
      final page = await ref
          .read(stockCountRepositoryProvider)
          .products(widget.countId, filter: CountFilter.pending, search: code);
      final counted = page.rows.isEmpty
          ? await ref.read(stockCountRepositoryProvider).products(widget.countId, filter: CountFilter.counted, search: code)
          : page;
      if (!mounted) return;
      if (counted.rows.length == 1) {
        await _open(counted.rows.single);
      }
    } on ApiFailure {
      // The list below still searches for it.
    }
    if (mounted) unawaited(_load());
  }

  Future<void> _open(CountRow row) async {
    final result = await showSaleSheet<CountResult>(
      context,
      builder: (_) => ShelfSheet(countId: widget.countId, product: row.product, line: row.line),
    );
    if (result == null || !mounted) return;
    final t = AppLocalizations.of(context);
    unawaited(HapticFeedback.lightImpact());
    showNote(context, t.cntSaved(result.product.name));
    setState(() {
      _summary = result.summary;
      final updated = CountRow(product: result.product, line: result.line);
      // Counted: it leaves «not yet»; elsewhere it stays in place with its new line.
      _rows = [
        for (final r in _rows)
          if (r.product.id != row.product.id)
            r
          else if (_filter != CountFilter.pending && !(_filter == CountFilter.diff && result.line.difference.isZero))
            updated,
      ];
    });
    ref.invalidate(countStatusProvider);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return PopScope(
      onPopInvokedWithResult: (_, _) => ref.invalidate(countStatusProvider),
      child: Scaffold(
        appBar: AppBar(title: Text(t.cntStep2)),
        body: Column(
          children: [
            Container(
              color: HisbahColors.surface,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CountProgress(summary: _summary),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('count.search'),
                          controller: _search,
                          onChanged: _onSearch,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: t.cntSearch,
                            prefixIcon: const Icon(Icons.search_rounded),
                            filled: true,
                            fillColor: HisbahColors.raised,
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        key: const Key('count.scan'),
                        tooltip: t.cntScan,
                        onPressed: _scan,
                        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                        icon: const Icon(Icons.qr_code_scanner_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  OptionRow(
                    gap: 6,
                    children: [
                      for (final (filter, label) in [
                        (CountFilter.pending, t.cntFilterPending),
                        (CountFilter.counted, t.cntFilterCounted),
                        (CountFilter.diff, t.cntFilterDiff),
                      ])
                        OptionButton(
                          key: Key('count.filter.${filter.name}'),
                          label: label,
                          fontSize: 13,
                          height: 40,
                          selected: _filter == filter,
                          onTap: () => _setFilter(filter),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: HisbahColors.border),
            Expanded(
              child: FadeSwitcher(
                fill: true,
                child: _loading
                    ? const LoadingView(key: ValueKey('count.loading'))
                    : _failed
                    ? ErrorView(key: const ValueKey('count.error'), message: t.listLoadError, onRetry: _load)
                    : _rows.isEmpty
                    ? EmptyView(
                        key: ValueKey('count.empty.${_filter.name}'),
                        icon: _filter == CountFilter.pending ? Icons.task_alt_rounded : Icons.inventory_2_outlined,
                        title: _search.text.trim().isNotEmpty
                            ? t.cntEmptySearch
                            : switch (_filter) {
                                CountFilter.pending => t.cntEmptyPending,
                                CountFilter.counted => t.cntEmptyCounted,
                                CountFilter.diff => t.cntEmptyDiff,
                              },
                      )
                    : RefreshIndicator(
                        key: const ValueKey('count.list'),
                        onRefresh: _load,
                        child: ListView.separated(
                          controller: _scroll,
                          padding: const EdgeInsets.fromLTRB(0, 4, 0, 24),
                          itemCount: _rows.length + (_loadingMore ? 1 : 0),
                          separatorBuilder: (_, _) => const Divider(height: 1, indent: 16, endIndent: 16, color: HisbahColors.border),
                          itemBuilder: (context, i) => i == _rows.length
                              ? const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))
                              : _CountRowTile(row: _rows[i], onTap: () => _open(_rows[i])),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountRowTile extends StatelessWidget {
  const _CountRowTile({required this.row, required this.onTap});

  final CountRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = row.product;
    final line = row.line;
    final (String status, StatusTone? tone) = line == null
        ? (t.cntInApp(countQty(t, p.currentStock, p.unit)), null)
        : line.difference.isZero
        ? (t.cntRowSame, StatusTone.success)
        : line.isShortage
        ? (t.cntRowShort(countQty(t, line.moved, line.unit)), StatusTone.debt)
        : (t.cntRowOver(countQty(t, line.moved, line.unit)), StatusTone.paid);
    return InkWell(
      key: Key('count.row.${p.id}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  if (line != null)
                    Text(
                      t.cntRowCounted(countQty(t, line.counted, line.unit), countQty(t, line.stockBefore, line.unit)),
                      style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted),
                    )
                  else
                    Text(status, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
                ],
              ),
            ),
            if (line != null && tone != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: tone.bg, borderRadius: BorderRadius.circular(HisbahRadius.chip)),
                child: Text(status, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tone.fg)),
              )
            else
              const Icon(Icons.chevron_left_rounded, color: HisbahColors.inkMuted),
          ],
        ),
      ),
    );
  }
}

/// «كم على الرف؟»: what is on the shelf for one product, in pieces or kg; a product sold by the
/// carton can be counted as cartons plus loose pieces. Shows the difference and its value before
/// anything is sent. Pops with the server's answer.
class ShelfSheet extends ConsumerStatefulWidget {
  const ShelfSheet({super.key, required this.countId, required this.product, this.line});

  final int countId;
  final Product product;
  final CountLine? line;

  @override
  ConsumerState<ShelfSheet> createState() => _ShelfSheetState();
}

class _ShelfSheetState extends ConsumerState<ShelfSheet> {
  final _quantity = TextEditingController();
  final _cartons = TextEditingController();
  bool _saving = false;
  String? _error;
  late String _operation = _newOperation();

  String _newOperation() => 'count-${widget.countId}-${widget.product.id}-${DateTime.now().microsecondsSinceEpoch}';

  bool get _byCarton => widget.product.hasPack && !widget.product.isWeighed;

  @override
  void dispose() {
    _quantity.dispose();
    _cartons.dispose();
    super.dispose();
  }

  /// What was typed, in the product's unit; null while invalid or empty.
  Quantity? _counted() {
    final p = widget.product;
    final loose = _quantity.text.trim();
    final cartons = _cartons.text.trim();
    if (loose.isEmpty && cartons.isEmpty) return null;
    final pattern = p.isWeighed ? RegExp(r'^\d{1,7}(\.\d{1,3})?$') : RegExp(r'^\d{1,7}$');
    if (loose.isNotEmpty && !pattern.hasMatch(loose)) return null;
    if (cartons.isNotEmpty && !RegExp(r'^\d{1,5}$').hasMatch(cartons)) return null;
    final pieces = loose.isEmpty ? Quantity.zero : Quantity.parse(loose);
    final packed = cartons.isEmpty ? Quantity.zero : Quantity.whole(int.parse(cartons) * (p.packSize ?? 1));
    return pieces + packed;
  }

  Future<void> _save() async {
    final counted = _counted();
    if (counted == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final t = AppLocalizations.of(context);
    try {
      final result = await ref
          .read(stockCountRepositoryProvider)
          .count(widget.countId, widget.product, counted, operationId: _operation);
      if (mounted) Navigator.of(context).pop(result);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = switch (failure) {
          ValidationFailed(:final fieldErrors) => fieldErrors.values.expand((e) => e).firstOrNull ?? failure.message,
          BusinessRuleViolation(:final fieldErrors) => fieldErrors.values.expand((e) => e).firstOrNull ?? failure.message,
          UnexpectedFailure(code: 'STOCK_COUNT_CLOSED') => t.cntClosed,
          Forbidden() => t.prodViewOnly,
          NetworkFailure() => t.formNetwork,
          _ => failure.message ?? t.staffActionError,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = widget.product;
    final counted = _counted();
    final typed = _quantity.text.trim().isNotEmpty || _cartons.text.trim().isNotEmpty;
    final change = counted == null ? null : counted - p.currentStock;
    final value = change == null ? null : _value(p, change);
    final unit = countUnitWord(t, p.unit);

    return FormSheet(
      header: SheetHeader(
        title: p.name,
        subtitle: Text(
          t.cntSheetSub(countQty(t, p.currentStock, p.unit)),
          style: const TextStyle(fontSize: 14, color: HisbahColors.inkMuted),
        ),
        closeLabel: t.cancel,
        onClose: _saving ? null : () => Navigator.of(context).pop(),
      ),
      action: FilledButton(
        key: const Key('shelf.save'),
        onPressed: _saving || counted == null ? null : _save,
        child: BusyLabel(busy: _saving, label: t.cntSave),
      ),
      children: [
        if (_byCarton) ...[
          MoreField(
            fieldKey: 'shelf.cartons',
            label: t.cntCartons,
            hint: t.cntCartonHint(p.packSize ?? 0),
            controller: _cartons,
            ltr: true,
            keyboard: TextInputType.number,
            enabled: !_saving,
            onChanged: (_) => setState(() => _operation = _newOperation()),
          ),
        ],
        MoreField(
          fieldKey: 'shelf.quantity',
          label: _byCarton ? t.cntLoose : t.cntShelfLabel(unit),
          hint: t.phAdjustQty,
          controller: _quantity,
          required: !_byCarton,
          ltr: true,
          keyboard: TextInputType.numberWithOptions(decimal: p.isWeighed),
          error: typed && counted == null ? (p.isWeighed ? t.adjInvalidKg : t.adjInvalidPiece) : _error,
          enabled: !_saving,
          action: TextInputAction.done,
          onChanged: (_) => setState(() => _operation = _newOperation()),
          onSubmitted: _save,
        ),
        if (change != null)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            child: _Preview(
              key: ValueKey(change.milli.sign),
              text: change.isZero
                  ? t.cntPreviewSame
                  : change.isNegative
                  ? t.cntPreviewShort(countQty(t, Quantity.zero - change, p.unit), shekel(value!))
                  : t.cntPreviewOver(countQty(t, change, p.unit), shekel(value!)),
              tone: change.isZero ? StatusTone.success : (change.isNegative ? StatusTone.debt : StatusTone.paid),
            ),
          ),
      ],
    );
  }

  /// The change at the product's selling price, without its sign.
  static Money _value(Product p, Quantity change) {
    final moved = change.isNegative ? Quantity.zero - change : change;
    return Money.cents((p.price.cents * moved.milli / 1000).round());
  }
}

class _Preview extends StatelessWidget {
  const _Preview({super.key, required this.text, required this.tone});

  final String text;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('shelf.preview'),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(color: tone.bg, borderRadius: BorderRadius.circular(12)),
    child: Text(text, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: tone.fg)),
  );
}
