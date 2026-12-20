import 'package:flutter/material.dart';

import '../../../core/images/product_images.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../sale/presentation/sale_widgets.dart';
import '../domain/clothing.dart';

/// One clothing model in a list of products: its name, price, the sizes it comes in and the pieces
/// on the shelf. A tap opens its size grid.
class ModelSearchRow extends StatelessWidget {
  const ModelSearchRow({super.key, required this.model, required this.divider, required this.onTap});

  final ClothingModel model;
  final bool divider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final first = model.first;
    final sizes = model.sizes.where((s) => s.isNotEmpty).join(' · ');
    final regular = first.regularPrice;
    return InkWell(
      key: Key('productSearch.model.${model.groupId}'),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(border: divider ? const Border(top: BorderSide(color: HisbahColors.border)) : null),
        child: Row(
          children: [
            if (first.imageUrl != null) ...[
              ProductPhoto(url: first.imageUrl, size: 44),
              const SizedBox(width: 10),
            ] else ...[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: HisbahColors.primaryTint, borderRadius: BorderRadius.circular(HisbahRadius.chip)),
                child: const Icon(Icons.checkroom_outlined, color: HisbahColors.primary),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(model.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Num(shekel(first.price), size: 13, weight: FontWeight.w600, color: HisbahColors.inkMuted),
                      if (regular != null)
                        Text(
                          shekel(Money.parse(regular)),
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(fontSize: 12, color: HisbahColors.inkSubtle, decoration: TextDecoration.lineThrough),
                        ),
                      if (sizes.isNotEmpty)
                        Text(sizes, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(t.stockWord, style: const TextStyle(fontSize: 12, color: HisbahColors.inkMuted)),
                Num(
                  '${model.pieces}',
                  size: 14,
                  weight: FontWeight.w700,
                  color: model.pieces <= 0 ? StatusTone.error.fg : HisbahColors.ink,
                ),
              ],
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_left_rounded, color: HisbahColors.inkSubtle),
          ],
        ),
      ),
    );
  }
}
