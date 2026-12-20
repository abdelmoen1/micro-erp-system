import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../core/widgets/ltr_value.dart';
import '../../../l10n/app_localizations.dart';
import '../../more/presentation/more_widgets.dart';
import '../../sale/presentation/product_search_sheet.dart';
import '../../sale/presentation/sale_widgets.dart';
import '../../scanner/presentation/scanner_screen.dart';
import '../domain/product.dart';
import '../domain/product_code_payload.dart';

// Flavours: Pringles, Number One dark and plain, cola… each flavour has its own barcode, but the shop
// sells them as one product (one name, one price, one stock, one line on the supplier's invoice).
// A flavour's barcode is an extra barcode of that product.

/// What to do with a barcode the store does not know.
enum UnknownCodeChoice { newProduct, flavour }

/// «باركود جديد»: a new product (goods received), or another flavour of a product the shop has.
/// A clothing shop ([clothing]) reads it as its own trade does: the factory barcode of a new model
/// (received in its sizes, the code on one of them), or of a size of a model it already has.
Future<UnknownCodeChoice?> askUnknownCode(BuildContext context, String code, {bool clothing = false}) =>
    showSaleSheet<UnknownCodeChoice>(
  context,
  builder: (sheetContext) {
    final t = AppLocalizations.of(sheetContext);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHeader(
            title: t.flavourChoiceTitle,
            subtitle: LtrValue(formatBarcode(code), style: const TextStyle(color: HisbahColors.inkMuted)),
            closeLabel: t.cancel,
          ),
          const SizedBox(height: 14),
          _ChoiceTile(
            key: const Key('unknownCode.new'),
            icon: clothing ? Icons.checkroom_outlined : Icons.inventory_2_outlined,
            title: clothing ? t.cloNewModel : t.flavourChoiceNew,
            body: clothing ? t.cloCodeNewBody : t.flavourChoiceNewBody,
            onTap: () => Navigator.of(sheetContext).pop(UnknownCodeChoice.newProduct),
          ),
          const SizedBox(height: 10),
          _ChoiceTile(
            key: const Key('unknownCode.flavour'),
            icon: clothing ? Icons.straighten_rounded : Icons.layers_outlined,
            title: clothing ? t.cloCodeExisting : t.flavourChoiceAttach,
            body: clothing ? t.cloCodeExistingBody : t.flavourChoiceAttachBody,
            onTap: () => Navigator.of(sheetContext).pop(UnknownCodeChoice.flavour),
          ),
        ],
      ),
    );
  },
);

/// Picks the product [code] is a flavour of and links them. The product, or null when the owner
/// backed out or the server refused (the reason is shown). A clothing shop ([clothing]) picks the
/// model, then the size and colour the factory barcode is on (sold out or not).
Future<Product?> attachAsFlavour(BuildContext context, WidgetRef ref, String code, {bool clothing = false}) async {
  final t = AppLocalizations.of(context);
  final picked = await showProductSearch(
    context,
    title: clothing ? t.cloCodeWhichModel : t.flavourPickTitle,
    anySize: clothing,
  );
  if (picked == null || !context.mounted) return null;
  try {
    final product = await ref.read(productRepositoryProvider).addBarcode(picked.id, code);
    if (context.mounted) showNote(context, t.flavourAttached(product.name));
    return product;
  } on ApiFailure catch (failure) {
    if (context.mounted) showNote(context, _reason(t, failure));
    return null;
  }
}

String _reason(AppLocalizations t, ApiFailure failure) => switch (failure) {
  ValidationFailed(:final fieldErrors) => fieldErrors.values.expand((e) => e).firstOrNull ?? failure.message ?? t.flavourFailed,
  NetworkFailure() => t.flavourNeedsInternet,
  _ => failure.message ?? t.flavourFailed,
};

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({super.key, required this.icon, required this.title, required this.body, required this.onTap});

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: HisbahColors.raised,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, size: 28, color: HisbahColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(body, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded, color: HisbahColors.inkMuted),
          ],
        ),
      ),
    ),
  );
}

/// Product page: one line for the flavours sold as this product (how many, or «+» to add the first),
/// so the stock and its movements stay where the eye expects them. It opens [ProductBarcodesSheet].
/// [onChanged] reloads the page after a flavour was added or removed.
class ProductBarcodesCard extends StatelessWidget {
  const ProductBarcodesCard({super.key, required this.product, required this.canEdit, required this.onChanged});

  final Product product;
  final bool canEdit;
  final VoidCallback onChanged;

  Future<void> _open(BuildContext context) async {
    final changed = await showSaleSheet<bool>(context, builder: (_) => ProductBarcodesSheet(product: product, canEdit: canEdit));
    if (changed == true) onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final count = product.barcodes.length;
    return LineCard(
      key: const Key('product.barcodes'),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.layers_outlined, size: 22, color: HisbahColors.primary),
              const SizedBox(width: 10),
              Expanded(child: Text(t.barcodesTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
              if (count > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(color: HisbahColors.primaryTint, borderRadius: BorderRadius.circular(999)),
                  child: Text('$count', style: const TextStyle(fontWeight: FontWeight.w700, color: HisbahColors.primary)),
                )
              else
                const Icon(Icons.add_rounded, color: HisbahColors.primary),
              const Icon(Icons.chevron_left_rounded, color: HisbahColors.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// The flavours of [product]: each barcode rings up this product. Owners and managers add one with
/// the camera or remove one. Pops true when the list changed.
class ProductBarcodesSheet extends ConsumerStatefulWidget {
  const ProductBarcodesSheet({super.key, required this.product, required this.canEdit});

  final Product product;
  final bool canEdit;

  @override
  ConsumerState<ProductBarcodesSheet> createState() => _ProductBarcodesSheetState();
}

class _ProductBarcodesSheetState extends ConsumerState<ProductBarcodesSheet> {
  late List<String> _codes = widget.product.barcodes;
  bool _busy = false;
  bool _changed = false;

  Future<void> _run(Future<Product> Function() change, {String? done}) async {
    final t = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final product = await change();
      if (!mounted) return;
      setState(() {
        _codes = product.barcodes;
        _changed = true;
      });
      if (done != null) showNote(context, done);
    } on ApiFailure catch (failure) {
      if (mounted) showNote(context, _reason(t, failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add() async {
    final t = AppLocalizations.of(context);
    final raw = await scanProductCode(context);
    if (raw == null || !mounted) return;
    final data = parseProductCode(raw);
    final code = data is ProductCodeData ? data.barcode : null;
    if (code == null || code.isEmpty) return;
    await _run(() => ref.read(productRepositoryProvider).addBarcode(widget.product.id, code), done: t.flavourAttached(widget.product.name));
  }

  Future<void> _remove(String code) async {
    final t = AppLocalizations.of(context);
    final ok = await confirmDanger(
      context,
      title: t.barcodesRemoveTitle(formatBarcode(code)),
      body: t.barcodesRemoveBody,
      action: t.barcodesRemove,
    );
    if (!ok || !mounted) return;
    await _run(() => ref.read(productRepositoryProvider).removeBarcode(widget.product.id, code));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(
              title: t.barcodesTitle,
              subtitle: Text(widget.product.name, style: const TextStyle(color: HisbahColors.inkMuted)),
              closeLabel: t.cancel,
              onClose: () => Navigator.of(context).pop(_changed),
            ),
            const SizedBox(height: 8),
            Text(t.barcodesEmpty, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
            const SizedBox(height: 8),
            for (final code in _codes)
              Row(
                children: [
                  const Icon(Icons.qr_code_2_rounded, size: 20, color: HisbahColors.inkMuted),
                  const SizedBox(width: 8),
                  Expanded(child: LtrValue(formatBarcode(code), style: const TextStyle(fontSize: 16))),
                  if (widget.canEdit)
                    IconButton(
                      key: Key('product.barcode.remove.$code'),
                      tooltip: t.barcodesRemove,
                      onPressed: _busy ? null : () => _remove(code),
                      icon: const Icon(Icons.close_rounded, color: HisbahColors.inkMuted),
                    ),
                ],
              ),
            if (widget.canEdit) ...[
              const SizedBox(height: 8),
              FilledButton.icon(
                key: const Key('product.barcode.add'),
                onPressed: _busy ? null : _add,
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: Text(t.barcodesAdd),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
