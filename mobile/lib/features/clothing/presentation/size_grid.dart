import 'package:flutter/material.dart';

import '../../../core/theme/hisbah_tokens.dart';
import '../../products/domain/product.dart';
import '../domain/clothing.dart';

/// A clothing model as the shop sees it: sizes across, colours down, one cell per size and colour.
/// [cell] draws what goes in each cell (the stock at the till, a quantity field when goods come in);
/// it gets null where the model has no such size and colour.
class SizeGrid extends StatelessWidget {
  const SizeGrid({super.key, required this.sizes, required this.colors, required this.cell, this.cellWidth = 64});

  final List<String> sizes;
  final List<String> colors;
  final Widget Function(String size, String color) cell;
  final double cellWidth;

  @override
  Widget build(BuildContext context) {
    final hasColors = colors.any((c) => c.isNotEmpty);
    const labelWidth = 76.0;
    // Many sizes scroll sideways; the colour names stay put on the start side.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (hasColors) const SizedBox(width: labelWidth),
              for (final size in sizes)
                SizedBox(
                  width: cellWidth + 6,
                  child: Text(
                    size,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: HisbahColors.inkMuted),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (final color in colors)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  if (hasColors)
                    SizedBox(
                      width: labelWidth,
                      child: Row(
                        children: [
                          ColorDot(name: color),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              color,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  for (final size in sizes)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: SizedBox(width: cellWidth, height: 52, child: cell(size, color)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A small swatch for the common Arabic colour names; a neutral ring for any other name.
class ColorDot extends StatelessWidget {
  const ColorDot({super.key, required this.name});

  final String name;

  static const _swatches = <String, Color>{
    'أسود': Color(0xFF1B1B1B),
    'أبيض': Color(0xFFFFFFFF),
    'أزرق': Color(0xFF2F5F9E),
    'كحلي': Color(0xFF1F2A44),
    'رمادي': Color(0xFF8A8D91),
    'بيج': Color(0xFFD9C7A7),
    'بني': Color(0xFF6B4A32),
    'أحمر': Color(0xFFB3261E),
    'أخضر': Color(0xFF2E6B3F),
    'زهري': Color(0xFFE79BB4),
    'أصفر': Color(0xFFE5C04A),
    'خمري': Color(0xFF6E1F2E),
    'زيتي': Color(0xFF5B5E2F),
    'سكني': Color(0xFFC9C3B8),
    'موف': Color(0xFF8E6BA8),
    'برتقالي': Color(0xFFE07A2E),
  };

  @override
  Widget build(BuildContext context) {
    final swatch = _swatches[name.trim()];
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: swatch ?? Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: HisbahColors.borderStrong),
      ),
    );
  }
}

/// A cell at the till: the pieces on the shelf; sold out shows «خلص» and cannot be picked, unless
/// [pickOut] (a factory barcode is being linked to a size, and a sold-out size still has one).
class StockCell extends StatelessWidget {
  const StockCell({
    super.key,
    required this.product,
    required this.outLabel,
    required this.onTap,
    this.selected = false,
    this.pickOut = false,
  });

  final Product? product;
  final String outLabel;
  final VoidCallback? onTap;
  final bool selected;
  final bool pickOut;

  @override
  Widget build(BuildContext context) {
    final p = product;
    if (p == null) {
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(HisbahRadius.chip),
          border: Border.all(color: HisbahColors.border),
        ),
        child: const Center(child: Text('—', style: TextStyle(color: HisbahColors.inkSubtle))),
      );
    }
    final pieces = p.currentStock.milli ~/ 1000;
    final out = pieces <= 0;
    final tone = out ? StatusTone.error : null;
    return Material(
      color: selected ? HisbahColors.primary : (tone?.bg ?? HisbahColors.primaryTint),
      borderRadius: BorderRadius.circular(HisbahRadius.chip),
      child: InkWell(
        key: Key('sizeGrid.${p.id}'),
        borderRadius: BorderRadius.circular(HisbahRadius.chip),
        onTap: out && !pickOut ? null : onTap,
        child: Center(
          child: Text(
            out ? outLabel : '$pieces',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontSize: out ? 13 : 17,
              fontWeight: FontWeight.w700,
              color: selected ? HisbahColors.onPrimary : (tone?.fg ?? HisbahColors.primaryPressed),
            ),
          ),
        ),
      ),
    );
  }
}

/// The model's rows sorted like the grid (colour, then size), for lists such as labels.
List<Product> gridOrder(ClothingModel model) => [
  for (final color in model.colors)
    for (final size in model.sizes)
      ?model.at(size, color),
];
