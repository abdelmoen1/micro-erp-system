import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../goods/domain/goods.dart';
import '../../more/presentation/more_widgets.dart';
import '../../products/domain/product.dart';
import '../../products/presentation/product_extras.dart' show presetColors, presetSizes;
import '../../sale/presentation/sale_widgets.dart';
import '../data/clothing_repository.dart';
import '../domain/clothing.dart';
import 'clothing_fields.dart';
import 'model_search_row.dart';
import 'size_grid.dart';

/// One delivery line from the grid, with the buying price per piece typed there (if any).
typedef ReceivedLine = ({GoodsLine line, Money? buy});

/// Goods come in as a model: pick it (or start a new one), tick its sizes and colours, type how
/// many of each arrived. Every size and colour becomes a line of the delivery with its own barcode
/// (the server gives one to those without), so the supplier step and the stock work as for any
/// other goods. Needs the internet: new sizes are created on the server first.
Future<List<ReceivedLine>?> openReceiveModel(BuildContext context) => Navigator.of(context, rootNavigator: true)
    .push<List<ReceivedLine>>(MaterialPageRoute(builder: (_) => const ReceiveModelScreen()));

class ReceiveModelScreen extends ConsumerStatefulWidget {
  const ReceiveModelScreen({super.key});

  @override
  ConsumerState<ReceiveModelScreen> createState() => _ReceiveModelScreenState();
}

class _ReceiveModelScreenState extends ConsumerState<ReceiveModelScreen> {
  bool _isNew = true;

  // An existing model.
  final _query = TextEditingController();
  Timer? _debounce;
  List<Object> _found = const [];
  bool _searching = false;
  ClothingModel? _model;

  // A new model.
  final _name = TextEditingController();
  final _price = TextEditingController();
  Set<String> _category = {};
  Set<String> _season = {};
  List<String> _categories = const [];
  List<String> _seasons = const [];

  // Both.
  final _cost = TextEditingController();
  Set<String> _sizes = {};
  Set<String> _colors = {};
  final _qty = <String, TextEditingController>{};

  bool _saving = false;
  String? _banner;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadLabels());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    for (final c in [_query, _name, _price, _cost, ..._qty.values]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadLabels() async {
    final labels = await ref.read(clothingRepositoryProvider).labels();
    if (!mounted) return;
    setState(() {
      _categories = labels.categories;
      _seasons = labels.seasons;
    });
  }

  TextEditingController _cell(String size, String color) =>
      _qty.putIfAbsent('$size|$color', () => TextEditingController());

  int _count(String size, String color) => int.tryParse(_qty['$size|$color']?.text.trim() ?? '') ?? 0;

  /// The grid's axes: what is ticked, or one unnamed size/colour when none is.
  List<String> get _gridSizes => _sizes.isEmpty ? [''] : (_sizes.toList()..sort(compareSizes));
  List<String> get _gridColors => _colors.isEmpty ? [''] : _orderedColors;

  List<String> get _orderedColors {
    final existing = _model?.colors.where(_colors.contains).toList() ?? <String>[];
    return [...existing, ..._colors.where((c) => !existing.contains(c))];
  }

  int get _total {
    var sum = 0;
    for (final s in _gridSizes) {
      for (final c in _gridColors) {
        sum += _count(s, c);
      }
    }
    return sum;
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _search);
  }

  Future<void> _search() async {
    final q = _query.text.trim();
    if (q.isEmpty) return setState(() => _found = const []);
    setState(() => _searching = true);
    try {
      final rows = await ref.read(productRepositoryProvider).search(q);
      if (!mounted) return;
      setState(() {
        _found = foldModels(rows.where((p) => !p.isWeighed).toList());
        _searching = false;
      });
    } on ApiFailure {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _choose(Object entry) async {
    final product = entry is ClothingModel ? entry.first : entry as Product;
    setState(() => _searching = true);
    try {
      final model = await ref.read(clothingRepositoryProvider).model(product);
      if (!mounted) return;
      setState(() {
        _model = model;
        _searching = false;
        _sizes = {for (final s in model.sizes) if (s.isNotEmpty) s};
        _colors = {for (final c in model.colors) if (c.isNotEmpty) c};
        final cost = model.first.costPrice;
        if (cost != null && _cost.text.isEmpty) _cost.text = Money.parse(cost).toApi();
      });
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _searching = false;
          _banner = failure is NetworkFailure ? AppLocalizations.of(context).cloNeedsInternet : failure.message;
        });
      }
    }
  }

  Money? _money(String text) {
    try {
      final value = Money.parse(text.trim());
      return value.isPositive ? value : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final price = _money(_price.text);
    if (_isNew && (_name.text.trim().isEmpty || price == null)) {
      return setState(() {
        _showErrors = true;
        _banner = t.cloNeedNamePrice;
      });
    }
    if (!_isNew && _model == null) return setState(() => _banner = t.cloPickModelFirst);
    if (_total <= 0) return setState(() => _banner = t.cloNeedQuantity);

    setState(() {
      _saving = true;
      _banner = null;
    });
    final repo = ref.read(clothingRepositoryProvider);
    final cost = _money(_cost.text);
    try {
      var root = _model?.first;
      if (_isNew) {
        root = await repo.createModel(
          name: _name.text,
          sellingPrice: price!.toApi(),
          costPrice: cost?.toApi(),
          category: _category.firstOrNull,
          season: _season.firstOrNull,
        );
      }
      final rows = _sizes.isEmpty && _colors.isEmpty
          ? await repo.ensureBarcodes(root!.id)
          : await repo.addSizes(root!.id, sizes: _sizes.toList(), colors: _colors.toList());
      // New rows have no barcode only if the server could not give one; ask once more.
      final ready = rows.any((p) => p.barcode == null || p.barcode!.isEmpty) ? await repo.ensureBarcodes(root.id) : rows;
      final model = ClothingModel.of(ready);

      final lines = <ReceivedLine>[];
      for (final color in _gridColors) {
        for (final size in _gridSizes) {
          final n = _count(size, color);
          final item = model.at(size, color);
          if (n <= 0 || item == null) continue;
          lines.add((
            line: GoodsLine(
              name: item.name,
              kind: GoodsKind.carton,
              sellingPrice: Money.parse(item.sellingPrice).toApi(),
              productId: item.id,
              barcode: item.barcode,
              cartons: n,
              packSize: 1,
            ),
            buy: cost ?? (item.costPrice == null ? null : Money.parse(item.costPrice!)),
          ));
        }
      }
      if (mounted) Navigator.of(context).pop(lines);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _banner = switch (failure) {
          NetworkFailure() => t.cloNeedsInternet,
          ValidationFailed(:final fieldErrors) => fieldErrors.values.expand((e) => e).firstOrNull ?? failure.message ?? t.formFailed,
          _ => failure.message ?? t.formFailed,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.cloReceiveTitle)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: true, label: Text(t.cloNewModel), icon: const Icon(Icons.add_rounded)),
                    ButtonSegment(value: false, label: Text(t.cloExistingModel), icon: const Icon(Icons.search_rounded)),
                  ],
                  selected: {_isNew},
                  onSelectionChanged: _saving
                      ? null
                      : (v) => setState(() {
                          _isNew = v.first;
                          _banner = null;
                        }),
                ),
                const SizedBox(height: 16),
                if (_banner != null) ...[
                  ToneCard(tone: StatusTone.error, icon: Icons.error_outline_rounded, title: _banner!, alert: true),
                  const SizedBox(height: 12),
                ],
                if (_isNew) ..._newModelFields(t) else ..._existingModel(t),
                if (_isNew || _model != null) ..._gridFields(t),
              ],
            ),
          ),
          ActionBar(
            child: FilledButton(
              key: const Key('clothingReceive.save'),
              onPressed: _saving ? null : _save,
              child: BusyLabel(busy: _saving, label: t.cloAddToDelivery(_total)),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _newModelFields(AppLocalizations t) => [
    MoreField(
      fieldKey: 'clothingReceive.name',
      label: t.cloModelName,
      hint: t.cloModelNameHint,
      controller: _name,
      required: true,
      enabled: !_saving,
      error: _showErrors && _name.text.trim().isEmpty ? t.cloNeedNamePrice : null,
    ),
    const SizedBox(height: 12),
    Row(
      children: [
        Expanded(
          child: MoreField(
            fieldKey: 'clothingReceive.price',
            label: t.cloSellPrice,
            controller: _price,
            required: true,
            keyboard: const TextInputType.numberWithOptions(decimal: true),
            ltr: true,
            enabled: !_saving,
            error: _showErrors && _money(_price.text) == null ? t.cloNeedNamePrice : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: _costField(t)),
      ],
    ),
    const SizedBox(height: 16),
    GroupLabel(t.cloCategory),
    const SizedBox(height: 8),
    PickChips(
      fieldKey: 'clothingReceive.category',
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
      fieldKey: 'clothingReceive.season',
      options: {..._seasons, ...defaultSeasons(t)}.toList(),
      picked: _season,
      single: true,
      enabled: !_saving,
      onChanged: (v) => setState(() => _season = v),
    ),
  ];

  Widget _costField(AppLocalizations t) => MoreField(
    fieldKey: 'clothingReceive.cost',
    label: t.cloCostPerPiece,
    controller: _cost,
    keyboard: const TextInputType.numberWithOptions(decimal: true),
    ltr: true,
    enabled: !_saving,
  );

  List<Widget> _existingModel(AppLocalizations t) {
    final model = _model;
    if (model != null) {
      return [
        LineCard(
          child: ListTile(
            leading: const Icon(Icons.checkroom_outlined, color: HisbahColors.primary),
            title: Text(model.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(t.cloPiecesInShop(model.pieces)),
            trailing: TextButton(
              onPressed: _saving ? null : () => setState(() => _model = null),
              child: Text(t.cloChangeModel),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _costField(t),
      ];
    }
    return [
      TextField(
        key: const Key('clothingReceive.search'),
        controller: _query,
        autofocus: true,
        onChanged: _onSearch,
        decoration: InputDecoration(
          hintText: t.productSearchHint,
          prefixIcon: const Icon(Icons.search, color: HisbahColors.inkMuted),
          filled: true,
          fillColor: HisbahColors.raised,
        ),
      ),
      const SizedBox(height: 10),
      if (_searching) const LinearProgressIndicator(minHeight: 2),
      if (_found.isNotEmpty)
        LineCard(
          color: HisbahColors.raised,
          radius: 16,
          child: Column(
            children: [
              for (final (i, entry) in _found.indexed)
                if (entry is ClothingModel)
                  ModelSearchRow(model: entry, divider: i > 0, onTap: () => _choose(entry))
                else if (entry is Product)
                  ListTile(
                    title: Text(entry.name),
                    subtitle: Text(t.varPieces(entry.currentStock.format(entry.unit))),
                    onTap: () => _choose(entry),
                  ),
            ],
          ),
        ),
    ];
  }

  List<Widget> _gridFields(AppLocalizations t) => [
    const SizedBox(height: 20),
    GroupLabel(t.varSizes),
    const SizedBox(height: 8),
    PickChips(
      fieldKey: 'clothingReceive.size',
      options: presetSizes,
      picked: _sizes,
      enabled: !_saving,
      onChanged: (v) => setState(() => _sizes = v),
    ),
    const SizedBox(height: 16),
    GroupLabel(t.varColors),
    const SizedBox(height: 8),
    PickChips(
      fieldKey: 'clothingReceive.color',
      options: presetColors,
      picked: _colors,
      enabled: !_saving,
      onChanged: (v) => setState(() => _colors = v),
    ),
    const SizedBox(height: 20),
    GroupLabel(t.cloHowMany),
    const SizedBox(height: 4),
    Text(t.cloHowManyNote, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
    const SizedBox(height: 10),
    SizeGrid(
      sizes: _gridSizes,
      colors: _gridColors,
      cell: (size, color) => TextField(
        key: Key('clothingReceive.qty.$size.$color'),
        controller: _cell(size, color),
        enabled: !_saving,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        decoration: const InputDecoration(hintText: '0', isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 14)),
        onChanged: (_) => setState(() {}),
      ),
    ),
    const SizedBox(height: 8),
    Text(t.cloTotalPieces(_total), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
  ];
}
