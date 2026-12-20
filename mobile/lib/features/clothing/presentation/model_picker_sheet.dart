import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../products/domain/product.dart';
import '../../sale/presentation/sale_widgets.dart';
import '../data/clothing_repository.dart';
import '../domain/clothing.dart';
import 'size_grid.dart';

/// At the till: a clothing model found by name opens as its grid, and one tap on a size and colour
/// puts that item on the bill. Sold-out cells cannot be picked, unless [anySize] (a factory barcode
/// is being linked to a size, which may be sold out today). [model] is shown at once when the
/// caller already has every row; otherwise the rows are loaded from [product]'s group.
Future<Product?> pickModelSize(BuildContext context, {required Product product, ClothingModel? model, bool anySize = false}) =>
    showSaleSheet<Product>(context, builder: (_) => ModelPickerSheet(product: product, model: model, anySize: anySize));

class ModelPickerSheet extends ConsumerStatefulWidget {
  const ModelPickerSheet({super.key, required this.product, this.model, this.anySize = false});

  final Product product;
  final ClothingModel? model;
  final bool anySize;

  @override
  ConsumerState<ModelPickerSheet> createState() => _ModelPickerSheetState();
}

class _ModelPickerSheetState extends ConsumerState<ModelPickerSheet> {
  ClothingModel? _model;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _model = widget.model;
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final model = await ref.read(clothingRepositoryProvider).model(widget.product);
      if (mounted) setState(() => _model = model);
    } on ApiFailure {
      // Keep what we had (the search rows); without any, say so.
      if (mounted && _model == null) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final model = _model;
    final price = model?.first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHeader(
            title: model?.name ?? ClothingModel.baseName(widget.product),
            subtitle: price == null ? null : _PriceLine(product: price),
            closeLabel: t.cancel,
          ),
          const SizedBox(height: 12),
          if (model == null && !_failed) const LinearProgressIndicator(minHeight: 2),
          if (_failed)
            ToneCard(
              tone: StatusTone.error,
              icon: Icons.wifi_off_rounded,
              title: t.formNetwork,
              alert: true,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(onPressed: _load, child: Text(t.retry)),
                ),
              ],
            ),
          if (model != null) ...[
            Text(widget.anySize ? t.cloCodeWhichSize : t.cloPickSize, style: const TextStyle(fontSize: 14, color: HisbahColors.inkMuted)),
            const SizedBox(height: 10),
            SizeGrid(
              sizes: model.sizes,
              colors: model.colors,
              cell: (size, color) {
                final item = model.at(size, color);
                return StockCell(
                  product: item,
                  outLabel: t.cloOut,
                  pickOut: widget.anySize,
                  onTap: item == null ? null : () => Navigator.of(context).pop(item),
                );
              },
            ),
            const SizedBox(height: 4),
            Text(t.cloPiecesInShop(model.pieces), style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
          ],
        ],
      ),
    );
  }
}

/// «45 ₪» or, during a markdown, the old price struck through beside the new one.
class _PriceLine extends StatelessWidget {
  const _PriceLine({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final regular = product.regularPrice;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Num(shekel(product.price), size: 15, weight: FontWeight.w700, color: HisbahColors.primary),
        if (regular != null) ...[
          const SizedBox(width: 8),
          Text(
            shekel(Money.parse(regular)),
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              fontSize: 13,
              color: HisbahColors.inkSubtle,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ],
    );
  }
}
