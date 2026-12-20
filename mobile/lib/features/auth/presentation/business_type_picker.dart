import 'package:flutter/material.dart';

import '../../../core/theme/hisbah_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/business_type.dart';

/// The name the shopkeeper sees for each kind of shop.
String businessTypeLabel(AppLocalizations t, BusinessType type) => switch (type) {
  BusinessType.grocery => t.bizGrocery,
  BusinessType.pharmacy => t.bizPharmacy,
  BusinessType.clothing => t.bizClothing,
  BusinessType.cosmetics => t.bizCosmetics,
  BusinessType.electronics => t.bizElectronics,
  BusinessType.stationery => t.bizStationery,
  BusinessType.produce => t.bizProduce,
  BusinessType.other => t.bizOther,
};

/// What the kind of shop adds to the app, or null when it adds nothing.
String? businessTypeNote(AppLocalizations t, BusinessType type) => switch (type) {
  BusinessType.pharmacy => t.bizPharmacyNote,
  BusinessType.clothing => t.bizClothingNote,
  BusinessType.cosmetics => t.bizCosmeticsNote,
  _ => null,
};

IconData businessTypeIcon(BusinessType type) => switch (type) {
  BusinessType.grocery => Icons.local_grocery_store_outlined,
  BusinessType.pharmacy => Icons.medication_outlined,
  BusinessType.clothing => Icons.checkroom_outlined,
  BusinessType.cosmetics => Icons.spa_outlined,
  BusinessType.electronics => Icons.phone_android_outlined,
  BusinessType.stationery => Icons.menu_book_outlined,
  BusinessType.produce => Icons.eco_outlined,
  BusinessType.other => Icons.storefront_outlined,
};

/// A two-column grid of shop kinds; one is always picked (grocery by default).
class BusinessTypePicker extends StatelessWidget {
  const BusinessTypePicker({super.key, required this.value, required this.onChanged, this.enabled = true});

  final BusinessType value;
  final ValueChanged<BusinessType> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: t.bizTitle,
      // Rows of two, without measuring the width first: the sign-up page sizes its steps by their
      // content (IntrinsicHeight), which a LayoutBuilder cannot answer.
      child: Column(
        children: [
          for (var i = 0; i < BusinessType.values.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 8),
            // Both tiles of a row as tall as the taller one.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + 2; j++) ...[
                    if (j > i) const SizedBox(width: 8),
                    Expanded(
                      child: j < BusinessType.values.length ? _tile(t, BusinessType.values[j]) : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tile(AppLocalizations t, BusinessType type) => _Tile(
    key: Key('business.${type.apiValue}'),
    icon: businessTypeIcon(type),
    label: businessTypeLabel(t, type),
    note: businessTypeNote(t, type),
    selected: type == value,
    onTap: enabled ? () => onChanged(type) : null,
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.icon,
    required this.label,
    required this.note,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? note;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const fg = HisbahColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? HisbahColors.primaryTint : HisbahColors.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HisbahRadius.field),
          side: BorderSide(color: selected ? HisbahColors.primary : HisbahColors.border, width: selected ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                children: [
                  Icon(icon, color: selected ? HisbahColors.primary : HisbahColors.inkMuted, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(label, style: const TextStyle(fontSize: 14, color: fg, fontWeight: FontWeight.w700)),
                        if (note != null)
                          Text(note!, style: const TextStyle(fontSize: 12, color: HisbahColors.inkMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
