import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/session_controller.dart';
import '../../goods/presentation/goods_flow.dart' show openGoodsFlow;
import '../../more/presentation/more_widgets.dart';
import '../../products/domain/product.dart';
import '../../products/presentation/extra_barcodes.dart';
import '../../products/presentation/product_detail_screen.dart' show AdjustStockSheet, unitWord;
import '../application/cart_controller.dart';
import '../domain/cart.dart';
import 'cart_widgets.dart';
import 'sale_widgets.dart';

// Selling while the shop is still being counted: a code the store does not know yet becomes a
// product at the till (name, price, what is on the shelf), and a product whose shelf ran out is
// counted right there. Owners and managers only, as everywhere products and stock change.

/// Owners and managers add products and correct stock; an employee only sells.
bool canStockAtTill(WidgetRef ref) {
  final session = ref.read(sessionProvider);
  return session is SignedIn && session.user.canOverride;
}

/// «نفد المخزون»: what is left of [product] for this cart, in its unit; nothing when the shelf is empty.
ScanFeedback outOfStockFeedback(AppLocalizations t, Cart cart, Product product, {required bool canCount, bool pack = false}) {
  final room = cart.roomFor(product, pack: pack);
  return ScanFeedback(
    ScanFeedbackKind.outOfStock,
    productName: product.name,
    quantity: room.isPositive ? '${room.format(product.unit)} ${unitWord(t, product)}' : '',
    canCount: canCount,
  );
}

/// «جرد»: the count sheet over the till. Returns the product with its new stock, or null when the
/// count was left or the fresh product could not be read.
Future<Product?> countAtTill(BuildContext context, WidgetRef ref, Product product) async {
  final message = await showSaleSheet<String>(context, builder: (_) => AdjustStockSheet(product: product));
  if (message == null || !context.mounted) return null;
  showNote(context, message);
  try {
    return await ref.read(productRepositoryProvider).product(product.id);
  } on ApiFailure {
    return null;
  }
}

/// The till's stock rules for the cart tab and the camera over it: every way into the cart goes
/// through here, so neither sells below zero, and both offer «جرد» and the new-product sheet.
mixin TillActions<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// The one-message slot under the search row (or under the camera frame).
  void showFeedback(ScanFeedback? feedback, {bool flash = false});

  /// Highlights the line just changed.
  void markJust(int productId);

  /// The weight sheet for a kg product (it sets the line through [applyWeight]).
  Future<void> openWeight(Product product);

  /// Runs [sheet] while the screen behind it must stay still (the camera pauses there).
  Future<R> covered<R>(String reason, Future<R> Function() sheet) => sheet();

  Product? _outOfStock;
  bool _outOfStockPack = false;

  CartController get till => ref.read(cartControllerProvider.notifier);

  /// «نفد المخزون» for [product]: the cart is unchanged, «جرد» is offered to owners and managers.
  void showOutOfStock(Product product, {bool pack = false}) {
    _outOfStock = product;
    _outOfStockPack = pack;
    unawaited(HapticFeedback.mediumImpact());
    showFeedback(
      outOfStockFeedback(
        AppLocalizations.of(context),
        ref.read(cartControllerProvider),
        product,
        canCount: canStockAtTill(ref),
        pack: pack,
      ),
    );
  }

  /// One more of [product] from search, a new product or a fresh count: +1 piece, or the weight.
  Future<void> addToTill(Product product, {bool pack = false}) async {
    if (product.isWeighed) return openWeight(product);
    final change = pack ? till.addPack(product) : till.addProduct(product);
    if (change == CartChange.outOfStock) {
      showOutOfStock(product, pack: pack);
      return;
    }
    final line = ref.read(cartControllerProvider).lineFor(product.id, pack: pack)!;
    markJust(product.id);
    showFeedback(
      ScanFeedback(
        line.quantity > Quantity.one ? ScanFeedbackKind.updated : ScanFeedbackKind.added,
        productName: product.name,
        quantity: line.quantity.format(pack ? ProductUnit.piece : product.unit),
      ),
      flash: true,
    );
  }

  /// The stepper's «+» on a line.
  void increment(CartLine line) {
    final change = till.setQuantity(line.product, line.quantity + Quantity.one, pack: line.pack);
    if (change == CartChange.outOfStock) return showOutOfStock(line.product, pack: line.pack);
    markJust(line.product.id);
  }

  /// The weight sheet's answer. False when the weight is more than the shelf holds.
  bool applyWeight(Product product, Quantity quantity) {
    if (till.setQuantity(product, quantity) == CartChange.done) return true;
    showOutOfStock(product);
    return false;
  }

  /// «جرد» on the out-of-stock message: count the shelf, then the product goes in as asked.
  Future<void> countOutOfStock() async {
    final product = _outOfStock;
    if (product == null) return;
    final pack = _outOfStockPack;
    showFeedback(null);
    final fresh = await covered('count', () => countAtTill(context, ref, product));
    if (fresh == null || !mounted) return;
    await addToTill(fresh, pack: pack && fresh.hasPack);
  }

  /// A code the store does not know: owners and managers choose a new product, recorded as goods
  /// received here (cartons, pieces, selling price, then the supplier's invoice), or another flavour
  /// of a product they have (the code is linked to it). Either way it then goes into the cart. An
  /// employee (or a choice left open) gets the «unknown code» message with search.
  /// A clothing shop: a new model received in its sizes (the code on one of them), or a size of a
  /// model it has; the size the code is on then goes into the cart.
  Future<void> addUnknown(String code) async {
    if (!canStockAtTill(ref)) {
      showFeedback(ScanFeedback(ScanFeedbackKind.unknown, code: code));
      return;
    }
    showFeedback(null);
    final clothing = ref.read(businessTypeProvider).sellsVariants;
    final choice = await covered('choice', () => askUnknownCode(context, code, clothing: clothing));
    if (!mounted) return;
    if (choice == UnknownCodeChoice.flavour) {
      final product = await covered('flavour', () => attachAsFlavour(context, ref, code, clothing: clothing));
      if (!mounted) return;
      if (product == null) return showFeedback(ScanFeedback(ScanFeedbackKind.unknown, code: code));
      return addToTill(product);
    }
    if (choice != UnknownCodeChoice.newProduct) {
      showFeedback(ScanFeedback(ScanFeedbackKind.unknown, code: code));
      return;
    }
    final saved = await covered('goods', () => openGoodsFlow(context, barcode: code));
    if (!mounted) return;
    Product? product;
    if (saved) {
      try {
        product = await ref.read(productRepositoryProvider).lookupByBarcode(code);
      } on ApiFailure {
        product = null;
      }
    }
    if (!mounted) return;
    if (product == null) {
      showFeedback(ScanFeedback(ScanFeedbackKind.unknown, code: code));
      return;
    }
    showNote(context, AppLocalizations.of(context).quickAddDone(product.name));
    await addToTill(product);
  }
}
