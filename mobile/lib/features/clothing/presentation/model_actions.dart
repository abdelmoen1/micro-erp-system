import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../more/presentation/more_widgets.dart';
import '../../products/domain/product.dart';
import '../../sale/presentation/sale_widgets.dart';
import '../data/clothing_repository.dart';
import '../domain/clothing.dart';
import 'clothing_fields.dart';
import 'labels_sheet.dart';
import 'size_grid.dart';

String _failureText(AppLocalizations t, ApiFailure failure) => switch (failure) {
  ValidationFailed(:final fieldErrors) => fieldErrors.values.expand((e) => e).firstOrNull ?? failure.message ?? t.formFailed,
  NetworkFailure() => t.cloNeedsInternet,
  Forbidden() => t.prodViewOnly,
  _ => failure.message ?? t.formFailed,
};

/// The model's own actions on its product page: tags for every size, the whole model's details,
/// and the end-of-season sale. [onChanged] reloads the page after a change.
class ClothingModelActions extends ConsumerWidget {
  const ClothingModelActions({super.key, required this.product, required this.canEdit, required this.onChanged});

  final Product product;
  final bool canEdit;
  final VoidCallback onChanged;

  Future<void> _labels(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    final repo = ref.read(clothingRepositoryProvider);
    try {
      // Sizes added before 2.0's labels may have no barcode yet: the owner gives them one here.
      var model = await repo.model(product);
      if (canEdit && model.rows.any((p) => p.barcode == null || p.barcode!.isEmpty)) {
        model = ClothingModel.of(await repo.ensureBarcodes(product.id));
      }
      if (!context.mounted) return;
      final items = [
        for (final p in gridOrder(model))
          if (p.barcode != null && p.barcode!.isNotEmpty)
            LabelItem(
              name: p.name,
              price: p.price,
              regularPrice: p.regularPrice == null ? null : Money.parse(p.regularPrice!),
              barcode: p.barcode!,
              // A size whose pieces came with a factory barcode is already tagged: none by default
              // (still there to raise, for a markdown sticker or a lost tag).
              copies: p.barcodes.isNotEmpty || p.currentStock.milli <= 0 ? 0 : p.currentStock.milli ~/ 1000,
            ),
      ];
      if (items.isEmpty) return showNote(context, t.cloNoBarcodes);
      await openLabelPrint(context, items);
      onChanged();
    } on ApiFailure catch (failure) {
      if (context.mounted) showNote(context, _failureText(t, failure));
    }
  }

  Future<void> _edit(BuildContext context) async {
    final done = await showSaleSheet<bool>(context, builder: (_) => ModelEditSheet(product: product));
    if (done == true && context.mounted) {
      showNote(context, AppLocalizations.of(context).cloModelSaved);
      onChanged();
    }
  }

  Future<void> _sale(BuildContext context) async {
    final done = await showSaleSheet<bool>(context, builder: (_) => MarkdownSheet(product: product));
    if (done == true) onChanged();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          key: const Key('clothing.labels'),
          onPressed: () => _labels(context, ref),
          icon: const Icon(Icons.sell_outlined, size: 20),
          label: Text(t.cloPrintLabels),
        ),
        if (canEdit) ...[
          OutlinedButton.icon(
            key: const Key('clothing.editModel'),
            onPressed: () => _edit(context),
            icon: const Icon(Icons.edit_outlined, size: 20),
            label: Text(t.cloEditModel),
          ),
          OutlinedButton.icon(
            key: const Key('clothing.markdown'),
            onPressed: () => _sale(context),
            icon: const Icon(Icons.percent_rounded, size: 20),
            label: Text(product.isMarkedDown ? t.cloOnSale : t.cloMarkdown),
          ),
        ],
      ],
    );
  }
}

/// The whole model at once: its name, selling and buying price, section and season.
class ModelEditSheet extends ConsumerStatefulWidget {
  const ModelEditSheet({super.key, required this.product});

  final Product product;

  @override
  ConsumerState<ModelEditSheet> createState() => _ModelEditSheetState();
}

class _ModelEditSheetState extends ConsumerState<ModelEditSheet> {
  late final _name = TextEditingController(text: ClothingModel.baseName(widget.product));
  late final _price = TextEditingController(text: Money.parse(widget.product.regularPrice ?? widget.product.sellingPrice).toApi());
  late final _cost = TextEditingController(
    text: widget.product.costPrice == null ? '' : Money.parse(widget.product.costPrice!).toApi(),
  );
  late Set<String> _category = {?widget.product.category};
  late Set<String> _season = {?widget.product.season};
  List<String> _categories = const [];
  List<String> _seasons = const [];
  bool _saving = false;
  String? _banner;

  @override
  void initState() {
    super.initState();
    ref.read(clothingRepositoryProvider).labels().then((labels) {
      if (mounted) {
        setState(() {
          _categories = labels.categories;
          _seasons = labels.seasons;
        });
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _cost.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    Money? price;
    try {
      price = Money.parse(_price.text.trim());
    } on FormatException {
      price = null;
    }
    if (_name.text.trim().isEmpty || price == null || !price.isPositive) {
      return setState(() => _banner = t.cloNeedNamePrice);
    }
    setState(() {
      _saving = true;
      _banner = null;
    });
    // A model on sale keeps its sale: the new price is its regular price, so only send it when it
    // changed and the model is not marked down.
    final onSale = widget.product.isMarkedDown;
    final priceChanged = price != Money.parse(widget.product.regularPrice ?? widget.product.sellingPrice);
    try {
      await ref.read(clothingRepositoryProvider).updateModel(widget.product.id, {
        'name': _name.text.trim(),
        if (priceChanged && !onSale) 'selling_price': price.toApi(),
        'cost_price': _cost.text.trim().isEmpty ? null : _cost.text.trim(),
        'category': _category.firstOrNull,
        'season': _season.firstOrNull,
      });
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

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final onSale = widget.product.isMarkedDown;
    return FormSheet(
      header: SheetHeader(title: t.cloEditModel, subtitle: Text(t.cloEditModelNote), closeLabel: t.cancel),
      action: FilledButton(
        key: const Key('modelEdit.save'),
        onPressed: _saving ? null : _save,
        child: BusyLabel(busy: _saving, label: t.cloSave),
      ),
      children: [
        if (_banner != null) ...[
          ToneCard(tone: StatusTone.error, icon: Icons.error_outline_rounded, title: _banner!, alert: true),
          const SizedBox(height: 12),
        ],
        MoreField(fieldKey: 'modelEdit.name', label: t.cloModelName, controller: _name, required: true, enabled: !_saving),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: MoreField(
                fieldKey: 'modelEdit.price',
                label: t.cloSellPrice,
                controller: _price,
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                ltr: true,
                enabled: !_saving && !onSale,
                helper: onSale ? t.cloPriceLockedOnSale : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MoreField(
                fieldKey: 'modelEdit.cost',
                label: t.cloCostPerPiece,
                controller: _cost,
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                ltr: true,
                enabled: !_saving,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GroupLabel(t.cloCategory),
        const SizedBox(height: 8),
        PickChips(
          options: {..._categories, ...defaultCategories(t)}.toList(),
          picked: _category,
          single: true,
          enabled: !_saving,
          onChanged: (v) => setState(() => _category = v),
        ),
        const SizedBox(height: 16),
        GroupLabel(t.cloSeason),
        const SizedBox(height: 8),
        PickChips(
          options: {..._seasons, ...defaultSeasons(t)}.toList(),
          picked: _season,
          single: true,
          enabled: !_saving,
          onChanged: (v) => setState(() => _season = v),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// «تصفية»: a % off this model, or its whole section or season, with the new price shown before
/// saving. A model already on sale can end it (prices go back).
class MarkdownSheet extends ConsumerStatefulWidget {
  const MarkdownSheet({super.key, required this.product});

  final Product product;

  @override
  ConsumerState<MarkdownSheet> createState() => _MarkdownSheetState();
}

enum _Scope { model, category, season }

class _MarkdownSheetState extends ConsumerState<MarkdownSheet> {
  final _percent = TextEditingController(text: '20');
  _Scope _scope = _Scope.model;
  bool _saving = false;
  String? _banner;

  @override
  void dispose() {
    _percent.dispose();
    super.dispose();
  }

  int? get _value {
    final n = int.tryParse(_percent.text.trim());
    return n == null || n < 1 || n > 90 ? null : n;
  }

  Money get _regular => Money.parse(widget.product.regularPrice ?? widget.product.sellingPrice);

  /// Like the server: rounded to the half shekel.
  Money? get _after {
    final p = _value;
    if (p == null) return null;
    final cents = (_regular.cents * (100 - p) / 100).round();
    final halves = (cents / 50).round().clamp(1, 1 << 30);
    return Money.cents(halves * 50);
  }

  ({int? groupId, String? category, String? season}) get _target => switch (_scope) {
    _Scope.model => (groupId: widget.product.groupId ?? widget.product.id, category: null, season: null),
    _Scope.category => (groupId: null, category: widget.product.category, season: null),
    _Scope.season => (groupId: null, category: null, season: widget.product.season),
  };

  Future<void> _run({required bool end}) async {
    final t = AppLocalizations.of(context);
    final percent = _value;
    if (!end && percent == null) return setState(() => _banner = t.cloPercentRange);
    setState(() {
      _saving = true;
      _banner = null;
    });
    final repo = ref.read(clothingRepositoryProvider);
    final target = _target;
    try {
      final changed = end
          ? await repo.endMarkdown(groupId: target.groupId, category: target.category, season: target.season)
          : await repo.markdown(percent: percent!, groupId: target.groupId, category: target.category, season: target.season);
      if (!mounted) return;
      showNote(context, end ? t.cloMarkdownEnded(changed) : t.cloMarkdownDone(changed));
      Navigator.of(context).pop(true);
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
    final after = _after;
    final category = widget.product.category;
    final season = widget.product.season;
    return FormSheet(
      header: SheetHeader(title: t.cloMarkdownTitle, subtitle: Text(t.cloMarkdownNote), closeLabel: t.cancel),
      action: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            key: const Key('markdown.apply'),
            onPressed: _saving ? null : () => _run(end: false),
            child: BusyLabel(busy: _saving, label: t.cloMarkdownApply),
          ),
          if (widget.product.isMarkedDown)
            TextButton(
              key: const Key('markdown.end'),
              onPressed: _saving ? null : () => _run(end: true),
              child: Text(t.cloMarkdownEnd),
            ),
        ],
      ),
      children: [
        if (_banner != null) ...[
          ToneCard(tone: StatusTone.error, icon: Icons.error_outline_rounded, title: _banner!, alert: true),
          const SizedBox(height: 12),
        ],
        GroupLabel(t.cloMarkdownOn),
        const SizedBox(height: 8),
        OptionRow(
          children: [
            OptionButton(label: t.cloThisModel, selected: _scope == _Scope.model, onTap: () => setState(() => _scope = _Scope.model)),
            if (category != null && category.isNotEmpty)
              OptionButton(label: category, selected: _scope == _Scope.category, onTap: () => setState(() => _scope = _Scope.category)),
            if (season != null && season.isNotEmpty)
              OptionButton(label: season, selected: _scope == _Scope.season, onTap: () => setState(() => _scope = _Scope.season)),
          ],
        ),
        const SizedBox(height: 16),
        MoreField(
          fieldKey: 'markdown.percent',
          label: t.cloPercent,
          controller: _percent,
          keyboard: TextInputType.number,
          ltr: true,
          enabled: !_saving,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final p in [10, 20, 30, 50])
              ActionChip(
                label: Text('$p%'),
                onPressed: _saving ? null : () => setState(() => _percent.text = '$p'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (after != null)
          LineCard(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(child: Text(t.cloNewPrice, style: const TextStyle(fontSize: 15))),
                  Text(
                    shekel(_regular),
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(color: HisbahColors.inkSubtle, decoration: TextDecoration.lineThrough),
                  ),
                  const SizedBox(width: 10),
                  Num(shekel(after), size: 20, weight: FontWeight.w700, color: HisbahColors.primary),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}
