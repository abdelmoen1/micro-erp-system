import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../core/api/api_failure.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../core/widgets/ltr_value.dart';
import '../../../l10n/app_localizations.dart';
import '../../clothing/presentation/model_actions.dart';
import '../../more/presentation/more_widgets.dart';
import '../../sale/presentation/sale_widgets.dart';
import '../data/product_repository.dart';
import '../domain/product.dart';
import 'product_detail_screen.dart' show openProduct;

// 2.0 · shop types. Clothing: every size × colour of a model is its own product (own barcode, own
// stock) and they share a group. Pharmacies and perfume shops: goods carry expiry dates; what is
// left of each date is worked out on the server, earliest date sold first.

/// Sizes offered with one tap; anything else is typed.
const presetSizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL', '3XL', '36', '37', '38', '39', '40', '41', '42', '43', '44', '45'];
const presetColors = ['أسود', 'أبيض', 'أزرق', 'كحلي', 'رمادي', 'بيج', 'بني', 'أحمر', 'أخضر', 'زهري'];

String _failureText(AppLocalizations t, ApiFailure failure) => switch (failure) {
  ValidationFailed(:final fieldErrors) => fieldErrors.values.expand((e) => e).firstOrNull ?? failure.message ?? t.formFailed,
  NetworkFailure() => t.formNetwork,
  Forbidden() => t.prodViewOnly,
  _ => failure.message ?? t.formFailed,
};

final _variantsProvider = FutureProvider.autoDispose.family<List<Product>, int>(
  (ref, id) => ref.watch(productRepositoryProvider).variants(id),
);

/// Product page · the model's sizes and colours, each one tappable; «+» adds more.
class ProductVariantsCard extends ConsumerWidget {
  const ProductVariantsCard({super.key, required this.product, required this.canEdit, required this.onChanged});

  final Product product;
  final bool canEdit;
  final VoidCallback onChanged;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final done = await showSaleSheet<bool>(context, builder: (_) => AddVariantsSheet(product: product));
    if (done != true || !context.mounted) return;
    ref.invalidate(_variantsProvider(product.id));
    showNote(context, AppLocalizations.of(context).varDone);
    onChanged();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final group = ref.watch(_variantsProvider(product.id));
    return LineCard(
      key: const Key('product.variants'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.checkroom_outlined, size: 22, color: HisbahColors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(t.varTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
                if (canEdit)
                  TextButton.icon(
                    key: const Key('variants.add'),
                    onPressed: () => _add(context, ref),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(t.varAddChip),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            group.when(
              loading: () => const LinearProgressIndicator(minHeight: 2),
              error: (_, _) => Text(t.formNetwork, style: const TextStyle(color: HisbahColors.inkMuted)),
              data: (items) {
                final sized = items.where((p) => p.size != null || p.color != null).toList();
                if (sized.isEmpty) {
                  return Text(t.varEmpty, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted));
                }
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final item in sized)
                      _VariantChip(
                        item: item,
                        current: item.id == product.id,
                        onTap: item.id == product.id
                            ? null
                            : () async {
                                if (await openProduct(context, item.id)) onChanged();
                              },
                      ),
                  ],
                );
              },
            ),
            // Clothing: tags for every size, the whole model's details, the end-of-season sale.
            const SizedBox(height: 12),
            ClothingModelActions(
              product: product,
              canEdit: canEdit,
              onChanged: () {
                ref.invalidate(_variantsProvider(product.id));
                onChanged();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _VariantChip extends StatelessWidget {
  const _VariantChip({required this.item, required this.current, required this.onTap});

  final Product item;
  final bool current;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final label = [item.size, item.color].whereType<String>().join(' · ');
    final out = item.currentStock.isZero || item.currentStock.milli < 0;
    return Material(
      color: current ? HisbahColors.primaryTint : HisbahColors.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HisbahRadius.chip),
        side: BorderSide(color: current ? HisbahColors.primary : HisbahColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(HisbahRadius.chip),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(
                t.varPieces(item.currentStock.format(item.unit)),
                style: TextStyle(fontSize: 12, color: out ? HisbahColors.danger : HisbahColors.inkMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Picks sizes and colours (presets or typed) and creates every missing combination.
class AddVariantsSheet extends ConsumerStatefulWidget {
  const AddVariantsSheet({super.key, required this.product});

  final Product product;

  @override
  ConsumerState<AddVariantsSheet> createState() => _AddVariantsSheetState();
}

class _AddVariantsSheetState extends ConsumerState<AddVariantsSheet> {
  final _sizes = <String>{};
  final _colors = <String>{};
  final _extraSizes = <String>[];
  final _extraColors = <String>[];
  final _sizeInput = TextEditingController();
  final _colorInput = TextEditingController();
  bool _saving = false;
  String? _banner;

  @override
  void initState() {
    super.initState();
    if (widget.product.size != null) _sizes.add(widget.product.size!);
    if (widget.product.color != null) _colors.add(widget.product.color!);
  }

  @override
  void dispose() {
    _sizeInput.dispose();
    _colorInput.dispose();
    super.dispose();
  }

  int get _count => (_sizes.isEmpty ? 1 : _sizes.length) * (_colors.isEmpty ? 1 : _colors.length);

  void _addTyped(TextEditingController input, Set<String> picked, List<String> extra) {
    final value = input.text.trim();
    if (value.isEmpty) return;
    setState(() {
      if (!extra.contains(value)) extra.add(value);
      picked.add(value);
      input.clear();
    });
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    if (_sizes.isEmpty && _colors.isEmpty) {
      setState(() => _banner = t.varNeedOne);
      return;
    }
    setState(() {
      _saving = true;
      _banner = null;
    });
    try {
      await ref
          .read(productRepositoryProvider)
          .addVariants(widget.product.id, sizes: _sizes.toList(), colors: _colors.toList());
      if (mounted) Navigator.of(context).pop(true);
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _saving = false;
          _banner = _failureText(t, failure);
        });
      }
    }
  }

  Widget _chips(List<String> options, Set<String> picked) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final option in options)
        FilterChip(
          label: Text(option),
          selected: picked.contains(option),
          onSelected: _saving ? null : (on) => setState(() => on ? picked.add(option) : picked.remove(option)),
          selectedColor: HisbahColors.primaryTint,
          checkmarkColor: HisbahColors.primary,
          side: BorderSide(color: picked.contains(option) ? HisbahColors.primary : HisbahColors.border),
        ),
    ],
  );

  Widget _typed(TextEditingController input, Set<String> picked, List<String> extra, String key) {
    final t = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: Key('variants.$key'),
              controller: input,
              enabled: !_saving,
              decoration: InputDecoration(hintText: t.varCustomHint, isDense: true),
              onSubmitted: (_) => _addTyped(input, picked, extra),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: t.varAddChip,
            onPressed: _saving ? null : () => _addTyped(input, picked, extra),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return FormSheet(
      header: SheetHeader(
        title: t.varAdd,
        subtitle: Text(widget.product.name, style: const TextStyle(color: HisbahColors.inkMuted)),
        closeLabel: t.cancel,
        onClose: _saving ? null : () => Navigator.of(context).pop(),
      ),
      action: FilledButton(
        key: const Key('variants.save'),
        onPressed: _saving ? null : _save,
        child: BusyLabel(busy: _saving, label: t.varCreate(_count)),
      ),
      children: [
        if (_banner != null) ...[
          ToneCard(tone: StatusTone.error, icon: Icons.error_outline_rounded, title: _banner!, alert: true),
          const SizedBox(height: 12),
        ],
        Text(t.varNote, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
        const SizedBox(height: 14),
        GroupLabel(t.varSizes),
        const SizedBox(height: 8),
        _chips([...presetSizes, ..._extraSizes], _sizes),
        _typed(_sizeInput, _sizes, _extraSizes, 'size'),
        const SizedBox(height: 18),
        GroupLabel(t.varColors),
        const SizedBox(height: 8),
        _chips([...presetColors, ..._extraColors], _colors),
        _typed(_colorInput, _colors, _extraColors, 'color'),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ---------------------------------------------------------------------------------------------
// Expiry dates

final _batchesProvider = FutureProvider.autoDispose.family<List<ExpiryBatch>, int>(
  (ref, id) => ref.watch(productRepositoryProvider).batches(id),
);

/// The colour that tells how close a date is: past → danger, within a month → warning.
StatusTone expiryTone(ExpiryBatch batch) => batch.expired
    ? StatusTone.error
    : batch.daysLeft <= 30
    ? StatusTone.warning
    : StatusTone.neutral;

String expiryWhen(AppLocalizations t, ExpiryBatch batch) => batch.expired
    ? t.expExpired
    : batch.daysLeft == 0
    ? t.expToday
    : t.expDaysLeft(batch.daysLeft);

/// Product page · its expiry dates with what is left of each; owners and managers add or remove one.
class ProductExpiryCard extends ConsumerWidget {
  const ProductExpiryCard({super.key, required this.product, required this.canEdit});

  final Product product;
  final bool canEdit;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final saved = await showSaleSheet<bool>(context, builder: (_) => AddExpirySheet(product: product));
    if (saved != true || !context.mounted) return;
    ref.invalidate(_batchesProvider(product.id));
    showNote(context, AppLocalizations.of(context).expSaved);
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, ExpiryBatch batch) async {
    final t = AppLocalizations.of(context);
    final ok = await confirmDanger(context, title: t.expRemoveTitle, body: batch.expiryDate, action: t.productDelete);
    if (!ok || !context.mounted) return;
    try {
      await ref.read(productRepositoryProvider).removeBatch(product.id, batch.id);
      ref.invalidate(_batchesProvider(product.id));
    } on ApiFailure catch (failure) {
      if (context.mounted) showNote(context, _failureText(t, failure));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final batches = ref.watch(_batchesProvider(product.id));
    return LineCard(
      key: const Key('product.expiry'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.event_outlined, size: 22, color: HisbahColors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(t.expTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
                if (canEdit)
                  TextButton.icon(
                    key: const Key('expiry.add'),
                    onPressed: () => _add(context, ref),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(t.varAddChip),
                  ),
              ],
            ),
            batches.when(
              loading: () => const Padding(padding: EdgeInsets.all(8), child: LinearProgressIndicator(minHeight: 2)),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(8),
                child: Text(t.formNetwork, style: const TextStyle(color: HisbahColors.inkMuted)),
              ),
              data: (rows) {
                final open = rows.where((b) => !b.nothingLeft).toList();
                if (open.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(0, 4, 8, 8),
                    child: Text(t.expEmpty, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
                  );
                }
                return Column(
                  children: [
                    for (final batch in open)
                      _BatchRow(
                        batch: batch,
                        unit: product.unit,
                        onRemove: canEdit ? () => _remove(context, ref, batch) : null,
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 4, 8, 4),
                      child: Text(t.expNote, style: const TextStyle(fontSize: 12, color: HisbahColors.inkSubtle)),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BatchRow extends StatelessWidget {
  const _BatchRow({required this.batch, required this.unit, this.onRemove});

  final ExpiryBatch batch;
  final ProductUnit unit;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final tone = expiryTone(batch);
    String q(String v) => isolateLtr(Quantity.parse(v).format(unit));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: tone.bg, borderRadius: BorderRadius.circular(HisbahRadius.chip)),
            child: LtrValue(batch.expiryDate, style: TextStyle(fontWeight: FontWeight.w700, color: tone.fg)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(expiryWhen(t, batch), style: TextStyle(fontWeight: FontWeight.w600, color: tone.fg)),
                Text(t.expLeft(q(batch.remaining), q(batch.quantity)), style: const TextStyle(fontSize: 12, color: HisbahColors.inkMuted)),
              ],
            ),
          ),
          if (onRemove != null)
            IconButton(
              tooltip: t.productDelete,
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline_rounded, color: HisbahColors.inkMuted),
            ),
        ],
      ),
    );
  }
}

/// A date (picked from a calendar) and how many of the goods carry it.
class AddExpirySheet extends ConsumerStatefulWidget {
  const AddExpirySheet({super.key, required this.product});

  final Product product;

  @override
  ConsumerState<AddExpirySheet> createState() => _AddExpirySheetState();
}

class _AddExpirySheetState extends ConsumerState<AddExpirySheet> {
  DateTime? _date;
  late final _quantity = TextEditingController(
    text: widget.product.currentStock.milli > 0 ? widget.product.currentStock.format(widget.product.unit) : '',
  );
  bool _saving = false;
  Map<String, String> _errors = const {};
  String? _banner;

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final picked = await pickExpiryDate(context, initial: _date ?? DateTime(now.year + 1, now.month, 1));
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final quantity = _quantity.text.trim();
    final errors = <String, String>{
      if (_date == null) 'expiry_date': t.expPickDate,
      if (_positive(quantity) == null)
        'quantity': t.expQuantity,
    };
    setState(() {
      _errors = errors;
      _banner = null;
    });
    if (errors.isNotEmpty) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(productRepositoryProvider)
          .addBatch(widget.product.id, expiryDate: DateFormat('yyyy-MM-dd').format(_date!), quantity: quantity);
      if (mounted) Navigator.of(context).pop(true);
    } on ValidationFailed catch (failure) {
      if (mounted) {
        setState(() {
          _saving = false;
          _errors = {
            for (final e in failure.fieldErrors.entries)
              if (e.value.isNotEmpty) e.key: e.value.first,
          };
          if (_errors.isEmpty) _banner = failure.message;
        });
      }
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _saving = false;
          _banner = _failureText(t, failure);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = widget.product;
    return FormSheet(
      header: SheetHeader(
        title: t.expAdd,
        subtitle: Text(p.name, style: const TextStyle(color: HisbahColors.inkMuted)),
        closeLabel: t.cancel,
        onClose: _saving ? null : () => Navigator.of(context).pop(),
      ),
      action: FilledButton(
        key: const Key('expiry.save'),
        onPressed: _saving ? null : _save,
        child: BusyLabel(busy: _saving, label: t.storeSave),
      ),
      children: [
        if (_banner != null) ...[
          ToneCard(tone: StatusTone.error, icon: Icons.error_outline_rounded, title: _banner!, alert: true),
          const SizedBox(height: 12),
        ],
        GroupLabel(t.expDate),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('expiry.date'),
          onPressed: _saving ? null : _pick,
          icon: const Icon(Icons.calendar_month_outlined),
          label: _date == null ? Text(t.expPickDate) : LtrValue(DateFormat('yyyy-MM-dd').format(_date!)),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(HisbahSize.field),
            side: BorderSide(color: _errors['expiry_date'] != null ? HisbahColors.danger : HisbahColors.borderStrong),
          ),
        ),
        if (_errors['expiry_date'] != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(_errors['expiry_date']!, style: const TextStyle(fontSize: 12, color: HisbahColors.danger)),
          ),
        const SizedBox(height: 16),
        MoreField(
          fieldKey: 'expiry.quantity',
          label: t.expQuantity,
          controller: _quantity,
          required: true,
          ltr: true,
          keyboard: p.isWeighed ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.number,
          error: _errors['quantity'],
          enabled: !_saving,
        ),
      ],
    );
  }
}

/// A calendar that starts on [initial] and allows dates from five years back to twenty ahead.
Future<DateTime?> pickExpiryDate(BuildContext context, {required DateTime initial}) {
  final now = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(now.year - 5),
    lastDate: DateTime(now.year + 20),
    initialEntryMode: DatePickerEntryMode.calendar,
    helpText: AppLocalizations.of(context).expPickDate,
  );
}

/// «قرب تنتهي صلاحيتها»: the goods that expire within [days], soonest first.
class ExpiringList extends ConsumerStatefulWidget {
  const ExpiringList({super.key});

  @override
  ConsumerState<ExpiringList> createState() => _ExpiringListState();
}

final _expiringProvider = FutureProvider.autoDispose.family<List<ExpiringItem>, int>(
  (ref, days) => ref.watch(productRepositoryProvider).expiring(days: days),
);

class _ExpiringListState extends ConsumerState<ExpiringList> {
  int _days = 60;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final items = ref.watch(_expiringProvider(_days));
    return RefreshIndicator(
      onRefresh: () => ref.refresh(_expiringProvider(_days).future),
      child: ListView(
        key: const Key('expiring.list'),
        padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final days in const [30, 60, 90, 180])
                ChoiceChip(
                  label: Text(t.expWithin(days)),
                  selected: _days == days,
                  onSelected: (_) => setState(() => _days = days),
                  selectedColor: HisbahColors.primaryTint,
                ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.when(
            loading: () => [const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))],
            error: (_, _) => [Text(t.formNetwork, style: const TextStyle(color: HisbahColors.inkMuted))],
            data: (rows) => rows.isEmpty
                ? [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Text(t.expListEmpty(_days), textAlign: TextAlign.center, style: const TextStyle(color: HisbahColors.inkMuted)),
                    ),
                  ]
                : [
                    for (final row in rows) ...[
                      LineCard(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(HisbahRadius.card),
                          onTap: () async {
                            if (await openProduct(context, row.product.id)) ref.invalidate(_expiringProvider(_days));
                          },
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(row.product.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                                ),
                                _BatchRow(batch: row.batch, unit: row.product.unit),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
          ),
        ],
      ),
    );
  }
}

/// The typed quantity when it is a number above zero, else null.
Quantity? _positive(String text) {
  try {
    final q = Quantity.parse(text.trim());
    return q.milli > 0 ? q : null;
  } on FormatException {
    return null;
  }
}

class ExpiringScreen extends StatelessWidget {
  const ExpiringScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context).expListTitle)),
    body: const ExpiringList(),
  );
}
