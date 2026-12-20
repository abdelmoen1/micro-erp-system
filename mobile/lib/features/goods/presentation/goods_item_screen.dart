import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../core/money/fixed_point.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../../core/widgets/ltr_value.dart';
import '../../../l10n/app_localizations.dart';
import '../../products/domain/product.dart';
import '../../products/presentation/product_extras.dart' show pickExpiryDate;
import '../../sale/presentation/sale_widgets.dart';
import '../domain/goods.dart';

/// What the item page opens with: a scan fills what it can, a known product fills the rest.
class GoodsItemSeed {
  const GoodsItemSeed({this.product, this.barcode, this.name});

  final Product? product;
  final String? barcode;
  final String? name;
}

/// One item of the delivery, on its own page after the camera closes: carton or weight, how many,
/// and the selling price. Pops the finished [GoodsLine].
class GoodsItemScreen extends ConsumerStatefulWidget {
  const GoodsItemScreen({super.key, this.seed = const GoodsItemSeed(), this.line, this.onAttachFlavour});

  final GoodsItemSeed seed;

  /// The line being edited, when it was tapped in the list.
  final GoodsLine? line;

  /// An unknown scanned code: «طعم تاني لصنف موجود؟» links it to a product the shop has. True when
  /// it was linked; the page then closes with no line and the delivery opens the code again.
  final Future<bool> Function()? onAttachFlavour;

  @override
  ConsumerState<GoodsItemScreen> createState() => _GoodsItemScreenState();
}

class _GoodsItemScreenState extends ConsumerState<GoodsItemScreen> {
  late final _name = TextEditingController(text: widget.line?.name ?? widget.seed.product?.name ?? widget.seed.name);
  late final _barcode = TextEditingController(text: _scanned ?? widget.line?.barcode);
  late final _cartons = TextEditingController(text: _lineCartons);
  late final _packSize = TextEditingController(text: _startingPackSize);
  late final _loose = TextEditingController(text: (widget.line?.loosePieces ?? 0) > 0 ? '${widget.line!.loosePieces}' : '');
  late final _cases = TextEditingController(text: (widget.line?.cases ?? 0) > 0 ? '${widget.line!.cases}' : '');
  late final _caseSize = TextEditingController(text: _startingCaseSize);
  late final _kilos = TextEditingController(text: _lineKilos);
  late final _sell = TextEditingController(text: widget.line?.sellingPrice ?? widget.seed.product?.sellingPrice);
  late GoodsKind _kind = widget.line?.kind ?? _productKind;

  /// 2.0: pharmacies and perfume shops note the goods' expiry date (optional).
  late DateTime? _expiry = DateTime.tryParse(widget.line?.expiryDate ?? '');

  /// Open when the line came by the case, or the product did last time.
  late bool _byCase = widget.line != null ? widget.line!.byCase : (widget.seed.product?.caseSize ?? 0) > 1;
  Map<String, String> _errors = const {};

  String get _lineCartons => widget.line != null && !widget.line!.isWeighed ? '${widget.line!.cartons}' : '';

  String get _lineKilos => widget.line?.isWeighed ?? false ? widget.line!.kilos.format(ProductUnit.kg) : '';

  String get _startingPackSize {
    final line = widget.line;
    if (line != null && !line.isWeighed) return '${line.packSize}';
    final size = widget.seed.product?.packSize;
    return size == null ? '' : '$size';
  }

  String get _startingCaseSize {
    final line = widget.line;
    final size = line != null && line.caseSize > 1 ? line.caseSize : widget.seed.product?.caseSize;
    return size == null ? '' : '$size';
  }

  GoodsKind get _productKind => (widget.seed.product?.isWeighed ?? false) ? GoodsKind.weight : GoodsKind.carton;

  /// The code the camera read: it stays as read, and a scanned item is never weighed.
  String? get _scanned => widget.seed.barcode;

  bool get _known => widget.seed.product != null || widget.line?.productId != null;

  /// A known product keeps its unit, and anything with a barcode is sold by the carton.
  bool get _kindLocked => _known || _scanned != null || (widget.line?.barcode != null);

  Future<void> _attachFlavour() async {
    final linked = await widget.onAttachFlavour!();
    if (linked && mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    for (final c in [_name, _barcode, _cartons, _packSize, _loose, _cases, _caseSize, _kilos, _sell]) {
      c.dispose();
    }
    super.dispose();
  }

  void _setKind(GoodsKind kind) => setState(() {
    _kind = kind;
    _errors = const {};
  });

  int? _whole(TextEditingController c) {
    final value = int.tryParse(c.text.trim());
    return value == null || value < 1 ? null : value;
  }

  /// Empty is 0: most deliveries have no opened carton, and a delivery may be only loose pieces.
  int? _count(TextEditingController c) {
    final text = c.text.trim();
    if (text.isEmpty) return 0;
    final value = int.tryParse(text);
    return value == null || value < 0 ? null : value;
  }

  Quantity? _kg() {
    try {
      final value = Quantity.parse(_kilos.text.trim());
      return value.milli > 0 ? value : null;
    } on FormatException {
      return null;
    }
  }

  Money? _price() {
    try {
      final value = Money.parse(_sell.text.trim());
      return value.isPositive ? value : null;
    } on FormatException {
      return null;
    }
  }

  void _save(AppLocalizations t) {
    final weighed = _kind == GoodsKind.weight;
    final barcode = _barcode.text.trim();
    final cartons = _count(_cartons);
    final loose = _count(_loose);
    final size = _whole(_packSize);
    final cases = _byCase ? _count(_cases) : 0;
    final caseSize = _whole(_caseSize);
    final hasCases = (cases ?? 0) > 0;
    final errors = <String, String>{
      if (_name.text.trim().isEmpty) 'name': t.formNameRequired,
      if (!weighed && barcode.isEmpty) 'barcode': t.goodsBarcodeRequired,
      if (!weighed && (cartons == null || (cartons == 0 && (loose ?? 0) == 0 && !hasCases))) 'cartons': t.goodsNumberRequired,
      if (!weighed && cases == null) 'cases': t.goodsNumberRequired,
      if (!weighed && hasCases && (caseSize == null || caseSize < 2)) 'caseSize': t.goodsCaseSizeRequired,
      if (!weighed && size == null) 'pack': t.goodsNumberRequired,
      if (!weighed && loose == null) 'loose': t.goodsNumberRequired,
      if (!weighed && loose != null && size != null && size > 1 && loose >= size) 'loose': t.goodsLooseTooMany,
      if (weighed && _kg() == null) 'kilos': t.goodsNumberRequired,
      if (_price() == null) 'sell': t.formPriceInvalid,
    };
    if (errors.isNotEmpty) return setState(() => _errors = errors);

    Navigator.of(context).pop(
      GoodsLine(
        productId: widget.line?.productId ?? widget.seed.product?.id,
        name: _name.text.trim(),
        barcode: weighed ? null : barcode,
        kind: _kind,
        cartons: weighed ? 0 : cartons!,
        packSize: weighed ? 1 : size!,
        loosePieces: weighed ? 0 : loose!,
        cases: weighed || !hasCases ? 0 : cases!,
        caseSize: weighed || !hasCases ? 0 : caseSize!,
        kilos: weighed ? _kg()! : Quantity.zero,
        sellingPrice: _price()!.toApi(),
        buyPrice: widget.line?.byCase == (hasCases && !weighed) ? widget.line?.buyPrice : null,
        cartonPrice: widget.line?.cartonPrice,
        expiryDate: _expiry == null ? null : DateFormat('yyyy-MM-dd').format(_expiry!),
      ),
    );
  }

  Widget _field(
    String key,
    String label,
    TextEditingController controller, {
    bool number = false,
    bool decimal = false,
    bool enabled = true,
  }) => GoodsField(
    fieldKey: Key('goodsItem.$key'),
    label: label,
    controller: controller,
    error: _errors[key],
    number: number,
    decimal: decimal,
    enabled: enabled,
    onChanged: () => setState(() {}),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final weighed = _kind == GoodsKind.weight;
    final cartons = _count(_cartons);
    final size = _whole(_packSize);
    final loose = _count(_loose) ?? 0;
    final caseCartons = _byCase ? (_count(_cases) ?? 0) * (_whole(_caseSize) ?? 0) : 0;
    final pieces = cartons == null || size == null ? 0 : (cartons + caseCartons) * size + loose;
    final scanned = _scanned;

    return Scaffold(
      appBar: AppBar(title: Text(widget.line == null ? t.formNewTitle : t.goodsItemEdit)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  if (scanned != null) ...[
                    Container(
                      key: const Key('goodsItem.scanned'),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(color: StatusTone.success.bg, borderRadius: BorderRadius.circular(HisbahRadius.field)),
                      child: Row(
                        children: [
                          Icon(Icons.check_rounded, size: 20, color: StatusTone.success.fg),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(t.goodsScanned, style: TextStyle(color: StatusTone.success.fg, fontWeight: FontWeight.w600)),
                          ),
                          Text(formatBarcode(scanned), textDirection: TextDirection.ltr, style: TextStyle(color: StatusTone.success.fg)),
                        ],
                      ),
                    ),
                    if (!_known && widget.onAttachFlavour != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          key: const Key('goodsItem.flavour'),
                          onPressed: _attachFlavour,
                          icon: const Icon(Icons.layers_outlined),
                          label: Text(t.goodsAttachFlavour),
                        ),
                      ),
                    const SizedBox(height: 14),
                  ],
                  if (!_kindLocked) ...[
                    OptionRow(
                      children: [
                        for (final (kind, label) in [(GoodsKind.carton, t.goodsKindCarton), (GoodsKind.weight, t.goodsKindWeight)])
                          OptionButton(
                            key: Key('goodsItem.kind.${kind.name}'),
                            label: label,
                            selected: _kind == kind,
                            solid: true,
                            height: 48,
                            fontSize: 16,
                            onTap: () => _setKind(kind),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],
                  _field('name', t.goodsName, _name, enabled: !_known),
                  const SizedBox(height: 14),
                  if (weighed)
                    _field('kilos', t.goodsKilos, _kilos, number: true, decimal: true)
                  else ...[
                    if (scanned == null) ...[
                      _field('barcode', t.goodsBarcode, _barcode, number: true),
                      const SizedBox(height: 14),
                    ],
                    SwitchListTile.adaptive(
                      key: const Key('goodsItem.byCase'),
                      contentPadding: EdgeInsets.zero,
                      value: _byCase,
                      onChanged: (open) => setState(() {
                        _byCase = open;
                        _errors = const {};
                      }),
                      title: Text(t.goodsByCase, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      subtitle: Text(t.goodsByCaseSub, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
                    ),
                    if (_byCase) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _field('cases', t.goodsCases, _cases, number: true)),
                          const SizedBox(width: 12),
                          Expanded(child: _field('caseSize', t.goodsCaseSize, _caseSize, number: true)),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _field('cartons', _byCase ? t.goodsCartonsOutside : t.goodsCartons, _cartons, number: true)),
                        const SizedBox(width: 12),
                        Expanded(child: _field('pack', t.goodsPackSize, _packSize, number: true)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _field('loose', t.goodsLoose, _loose, number: true),
                    if (pieces > 0) ...[
                      const SizedBox(height: 10),
                      Container(
                        key: const Key('goodsItem.pieces'),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: HisbahColors.primaryTint,
                          borderRadius: BorderRadius.circular(HisbahRadius.field),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(t.goodsQuantity, style: const TextStyle(color: HisbahColors.primary)),
                            Text(
                              t.goodsPieces('$pieces'),
                              style: const TextStyle(color: HisbahColors.primary, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 14),
                  _field('sell', weighed ? t.goodsSellKilo : t.goodsSellPiece, _sell, number: true, decimal: true),
                  if (ref.watch(businessTypeProvider).tracksExpiry) ...[
                    const SizedBox(height: 14),
                    Text(t.goodsExpiry, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const Key('goodsItem.expiry'),
                            onPressed: () async {
                              final now = DateTime.now();
                              final picked = await pickExpiryDate(context, initial: _expiry ?? DateTime(now.year + 1, now.month, 1));
                              if (picked != null) setState(() => _expiry = picked);
                            },
                            icon: const Icon(Icons.event_outlined),
                            label: _expiry == null
                                ? Text(t.expPickDate)
                                : LtrValue(DateFormat('yyyy-MM-dd').format(_expiry!)),
                            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(HisbahSize.field)),
                          ),
                        ),
                        if (_expiry != null)
                          IconButton(
                            tooltip: t.cancel,
                            onPressed: () => setState(() => _expiry = null),
                            icon: const Icon(Icons.close_rounded),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            ActionBar(
              child: FilledButton(
                key: const Key('goodsItem.save'),
                onPressed: () => _save(t),
                child: Text(widget.line == null ? t.goodsAddToList : t.goodsSaveLine),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A short label above the field: everything this flow asks for looks the same.
class GoodsField extends StatelessWidget {
  const GoodsField({
    super.key,
    required this.label,
    required this.controller,
    this.fieldKey,
    this.error,
    this.number = false,
    this.decimal = false,
    this.enabled = true,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final Key? fieldKey;
  final String? error;
  final bool number;
  final bool decimal;
  final bool enabled;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      TextField(
        key: fieldKey,
        controller: controller,
        enabled: enabled,
        onChanged: (_) => onChanged?.call(),
        keyboardType: number ? TextInputType.numberWithOptions(decimal: decimal) : TextInputType.text,
        inputFormatters: number ? const [LatinDigitsFormatter()] : null,
        textDirection: number ? TextDirection.ltr : null,
        textAlign: number ? TextAlign.end : TextAlign.start,
        style: TextStyle(fontSize: number ? 19 : 17, fontWeight: number ? FontWeight.w600 : FontWeight.w400),
        decoration: InputDecoration(filled: true, fillColor: HisbahColors.raised, errorText: error),
      ),
    ],
  );
}
