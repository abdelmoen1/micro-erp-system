import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../core/api/api_failure.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/motion/motion.dart';
import '../../../core/providers.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/session_controller.dart';
import '../../clothing/presentation/exchange_banner.dart';
import '../../more/presentation/more_widgets.dart' show MoreField, FormSheet, confirmDanger, showNote;
import '../../products/domain/product.dart';
import '../../shell/tab_screens.dart';
import '../application/cart_controller.dart';
import '../application/held_carts.dart';
import '../domain/cart.dart';
import 'cart_widgets.dart';
import 'checkout_screen.dart';
import 'product_search_sheet.dart';
import 'sale_scanner_screen.dart';
import 'sale_widgets.dart';
import 'sell_and_count.dart';
import 'weight_sheet.dart';

final _heldTime = DateFormat.Hm('en');

/// SCR-M-02 · cart (US-0505): scan or search, piece stepper, weight sheet for kg, exact total.
/// Never past the recorded stock; an unknown code becomes a product here; a customer's cart can
/// be held while the next one is served, and taken back from the strip on top.
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> with TillActions<CartScreen> {
  ScanFeedback? _feedback;
  int? _justId;
  Timer? _clearTimer;
  Timer? _loadingTimer;

  @override
  void dispose() {
    _clearTimer?.cancel();
    _loadingTimer?.cancel();
    super.dispose();
  }

  @override
  void showFeedback(ScanFeedback? feedback, {bool flash = false}) {
    _clearTimer?.cancel();
    setState(() => _feedback = feedback);
    if (flash) {
      _clearTimer = Timer(const Duration(milliseconds: 3200), () {
        if (mounted) setState(() => _feedback = null);
      });
    }
  }

  @override
  void markJust(int productId) => setState(() => _justId = productId);

  /// «مسح»: the camera stays open and fills the cart over it (sale_scanner_screen.dart).
  Future<void> _scan() async {
    showFeedback(null);
    await openSaleScanner(context);
  }

  Future<void> _handleCode(String code, {bool retry = false}) async {
    // «جارٍ البحث» only when the lookup is slower than 300 ms (hi-fi M-02 scan-loading).
    _loadingTimer?.cancel();
    _loadingTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) showFeedback(ScanFeedback(ScanFeedbackKind.loading, code: code));
    });
    final result = await till.scan(code, retry: retry);
    _loadingTimer?.cancel();
    if (!mounted) return;

    switch (result) {
      case ScanIgnored(:final code) when code.isNotEmpty:
        showFeedback(const ScanFeedback(ScanFeedbackKind.duplicate), flash: true);
      case ScanIgnored():
        break;
      case ScanAdded(:final line):
        unawaited(HapticFeedback.lightImpact());
        final again = line.quantity > Quantity.one;
        markJust(line.product.id);
        showFeedback(
          ScanFeedback(
            again ? ScanFeedbackKind.updated : ScanFeedbackKind.added,
            productName: line.product.name,
            quantity: line.quantity.format(line.product.unit),
          ),
          flash: true,
        );
      case ScanNeedsWeight(:final product):
        showFeedback(null);
        await openWeight(product);
      case ScanOutOfStock(:final product):
        showOutOfStock(product);
      case ScanUnknown(:final code):
        await addUnknown(code);
      case ScanFailed(:final code):
        showFeedback(ScanFeedback(ScanFeedbackKind.networkError, code: code));
    }
  }

  @override
  Future<void> openWeight(Product product) async {
    final existing = ref.read(cartControllerProvider).lineFor(product.id);
    final result = await showWeightSheet(context, product, current: existing?.quantity);
    if (result == null || !mounted) return;
    if (result.remove) {
      till.remove(product.id);
      return;
    }
    if (!applyWeight(product, result.quantity!)) return;
    markJust(product.id);
    if (existing == null) showFeedback(ScanFeedback(ScanFeedbackKind.weighedAdded, productName: product.name), flash: true);
  }

  Future<void> _search({String query = ''}) async {
    showFeedback(null);
    final product = await showProductSearch(context, initialQuery: query);
    if (product == null || !mounted) return;
    await addToTill(product);
  }

  void _checkout() {
    showFeedback(null);
    setState(() => _justId = null);
    Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => const CheckoutScreen()));
  }

  // ---- held carts ----

  String _labelOf(HeldCart held) {
    final t = AppLocalizations.of(context);
    // Its own number, given when held: taking another back never renumbers it.
    return held.label.isNotEmpty ? held.label : t.heldUnnamed(held.number);
  }

  /// «علّق»: the customer's cart goes aside under a name, and the till is free for the next one.
  Future<void> _hold() async {
    final t = AppLocalizations.of(context);
    final label = await _askLabel(title: t.holdTitle, body: t.holdBody, confirm: t.holdConfirm);
    if (label == null || !mounted) return;
    showFeedback(null);
    setState(() => _justId = null);
    final held = ref.read(heldCartsProvider.notifier).hold(label: label);
    showNote(context, t.holdDone(_labelOf(held)));
  }

  /// Takes [held] back and goes straight to payment. A cart on the till is held first, under a
  /// name asked for here.
  Future<void> _resume(HeldCart held) async {
    final t = AppLocalizations.of(context);
    final name = _labelOf(held);
    var labelForCurrent = '';
    if (!ref.read(cartControllerProvider).isEmpty) {
      final label = await _askLabel(title: t.heldSwapTitle, body: t.heldSwapBody(name), confirm: t.heldSwapConfirm);
      if (label == null || !mounted) return;
      labelForCurrent = label;
    }
    showFeedback(null);
    setState(() => _justId = null);
    ref.read(heldCartsProvider.notifier).resume(held, labelForCurrent: labelForCurrent);
    unawaited(_refreshTill(held.cart));
    _checkout();
  }

  /// The products of a cart taken back, as the server holds them now: a held cart may wait an
  /// hour while other customers buy the same goods. Offline, the held snapshot stays.
  Future<void> _refreshTill(Cart taken) async {
    final repo = ref.read(productRepositoryProvider);
    final ids = {for (final line in taken.lines) line.product.id};
    final fresh = <int, Product>{};
    Future<void> read(int id) async {
      try {
        fresh[id] = await repo.product(id);
      } on ApiFailure {
        // Offline or gone: this line keeps the snapshot it was held with.
      }
    }

    await Future.wait([for (final id in ids) read(id)]);
    if (!mounted || fresh.isEmpty) return;
    final now = ref.read(cartControllerProvider);
    // The cashier may have changed it meanwhile: only the lines' products are swapped.
    if (now.lines.length != taken.lines.length) return;
    till.replace(now.withProducts(fresh));
  }

  Future<void> _discard(HeldCart held) async {
    final t = AppLocalizations.of(context);
    final ok = await confirmDanger(
      context,
      title: t.heldDiscardTitle(_labelOf(held)),
      body: t.heldDiscardBody,
      action: t.heldDiscard,
    );
    if (ok && mounted) ref.read(heldCartsProvider.notifier).discard(held);
  }

  /// The name to hold a cart under; empty is fine («زبون 2»). Null when the cashier backed out.
  Future<String?> _askLabel({required String title, required String body, required String confirm}) =>
      showSaleSheet<String>(
        context,
        builder: (_) => _HoldSheet(title: title, body: body, confirm: confirm),
      );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final cart = ref.watch(cartControllerProvider);
    final held = ref.watch(heldCartsProvider);
    final session = ref.watch(sessionProvider);
    final storeName = session is SignedIn ? session.user.storeName : '';
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final stockChanged = cart.overStockLines.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: TabHeader(title: t.tabPos, storeName: storeName),
            ),
            // A swap in progress (clothing): what the customer is owed and the difference to take.
            const ExchangeBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('cart.search'),
                      onPressed: _search,
                      icon: const Icon(Icons.search, color: HisbahColors.inkMuted),
                      label: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(t.searchByName, style: const TextStyle(color: HisbahColors.inkSubtle, fontWeight: FontWeight.w500)),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: HisbahColors.surface,
                        side: const BorderSide(color: HisbahColors.borderStrong, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 112,
                    height: 52,
                    child: _ScanButton(filled: cart.isEmpty, label: t.scanShort, a11y: t.scanBarcode, onPressed: _scan),
                  ),
                ],
              ),
            ),
            if (held.isNotEmpty)
              _HeldStrip(
                held: held,
                labelOf: _labelOf,
                onOpen: _resume,
                onDiscard: _discard,
              ),
            // Each scan's message cross-fades over the last one; the slot folds away when it clears.
            FadeSwitcher(
              size: true,
              child: _feedback == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      key: ObjectKey(_feedback),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: ScanFeedbackCard(
                        feedback: _feedback!,
                        onAction: switch (_feedback!.kind) {
                          ScanFeedbackKind.unknown => () => _search(),
                          ScanFeedbackKind.networkError => () => _handleCode(_feedback!.code, retry: true),
                          ScanFeedbackKind.outOfStock => countOutOfStock,
                          _ => null,
                        },
                      ),
                    ),
            ),
            Expanded(
              child: FadeSwitcher(
                child: cart.isEmpty
                    ? ListView(
                        key: const ValueKey('cart.emptyList'),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                        children: const [_EmptyCart()],
                      )
                    : ListView(
                        key: const ValueKey('cart.lines'),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        children: [
                          if (stockChanged) ...[
                            ToneCard(
                              key: const Key('cart.stockChanged'),
                              tone: StatusTone.warning,
                              icon: Icons.inventory_2_outlined,
                              title: t.heldStockChanged,
                            ),
                            const SizedBox(height: 10),
                          ],
                          LineCard(
                            child: Column(
                              children: [
                                // A new line opens into the list instead of appearing at once.
                                for (final (i, line) in cart.lines.indexed)
                                  GrowIn(
                                    key: ValueKey('cart.grow.${line.product.id}${line.pack ? '.pack' : ''}'),
                                    child: CartLineRow(
                                      key: Key('cart.line.${line.product.id}${line.pack ? '.pack' : ''}'),
                                      line: line,
                                      divider: i > 0,
                                      justAdded: line.product.id == _justId,
                                      overStock: cart.exceedsStock(line),
                                      onIncrement: () => increment(line),
                                      onDecrement: () =>
                                          till.setQuantity(line.product, line.quantity - Quantity.one, pack: line.pack),
                                      onEditWeight: () => openWeight(line.product),
                                      onRemove: () => till.remove(line.product.id, pack: line.pack),
                                      onAddPack: () => addToTill(line.product, pack: true),
                                      onPrice: (price) => till.setPrice(line.product.id, price, pack: line.pack),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            ActionBar(
              bottomInset: bottomInset,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${t.linesCount(cart.lines.length)} · ${t.totalWord}',
                          style: const TextStyle(fontSize: 14, color: HisbahColors.inkMuted),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          // The total pops when it changes, so the cashier sees the scan counted.
                          child: Bump(
                            value: cart.total,
                            alignment: AlignmentDirectional.centerStart,
                            child: Num(
                              shekel(cart.total),
                              key: const Key('cart.total'),
                              size: 28,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!cart.isEmpty) ...[
                    SizedBox(
                      height: 52,
                      child: OutlinedButton.icon(
                        key: const Key('cart.hold'),
                        onPressed: _hold,
                        icon: const Icon(Icons.pause_circle_outline_rounded, size: 20),
                        label: Text(t.holdCart),
                        style: OutlinedButton.styleFrom(
                          // The theme's buttons are full width; this one sits beside «الدفع».
                          minimumSize: const Size(0, 52),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          side: const BorderSide(color: HisbahColors.primary, width: 1.5),
                          backgroundColor: HisbahColors.surface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  SizedBox(
                    width: 112,
                    child: FilledButton(
                      key: const Key('cart.checkout'),
                      onPressed: cart.isEmpty ? null : _checkout,
                      child: Text(t.payButton),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The carts waiting at the till, as a grid of cards: whose it is, how much, how many lines and
/// since when. A tap takes it straight to payment; × throws it away.
class _HeldStrip extends StatelessWidget {
  const _HeldStrip({
    required this.held,
    required this.labelOf,
    required this.onOpen,
    required this.onDiscard,
  });

  final List<HeldCart> held;
  final String Function(HeldCart) labelOf;
  final ValueChanged<HeldCart> onOpen;
  final ValueChanged<HeldCart> onDiscard;

  /// One card's height; two rows show at once and more scroll inside the grid.
  static const _cardHeight = 88.0;
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final rows = (held.length / 2).ceil();
    final height = rows <= 2 ? rows * _cardHeight + (rows - 1) * _gap : 2 * _cardHeight + _gap + _cardHeight / 2;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: Row(
              children: [
                const Icon(Icons.pause_circle_outline_rounded, size: 16, color: HisbahColors.inkMuted),
                const SizedBox(width: 6),
                Text(
                  '${t.heldTitle} · ${held.length}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: HisbahColors.inkMuted),
                ),
              ],
            ),
          ),
          SizedBox(
            height: height,
            child: GridView.builder(
              key: const Key('cart.held'),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: rows <= 2 ? const NeverScrollableScrollPhysics() : null,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: _cardHeight,
                mainAxisSpacing: _gap,
                crossAxisSpacing: _gap,
              ),
              itemCount: held.length,
              itemBuilder: (_, i) => GrowIn(
                key: ValueKey(held[i].id),
                child: _HeldCard(
                  held: held[i],
                  label: labelOf(held[i]),
                  onOpen: () => onOpen(held[i]),
                  onDiscard: () => onDiscard(held[i]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeldCard extends StatelessWidget {
  const _HeldCard({required this.held, required this.label, required this.onOpen, required this.onDiscard});

  final HeldCart held;
  final String label;
  final VoidCallback onOpen;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return PressScale(
      child: Material(
        key: Key('cart.held.${held.id}'),
        color: HisbahColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: HisbahColors.primary, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 2, 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, height: 1.35, fontWeight: FontWeight.w700, color: HisbahColors.ink),
                      ),
                      Num(shekel(held.cart.total), size: 15, weight: FontWeight.w700, color: HisbahColors.primary),
                      Text(
                        '${t.linesCount(held.cart.lines.length)} · ${_heldTime.format(held.heldAt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, height: 1.35, color: HisbahColors.inkMuted),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 36,
                  height: 36,
                  child: IconButton(
                    key: Key('cart.held.${held.id}.discard'),
                    tooltip: t.heldDiscard,
                    padding: EdgeInsets.zero,
                    onPressed: onDiscard,
                    icon: const Icon(Icons.close_rounded, size: 18, color: HisbahColors.inkMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The hold sheet: what to call this customer (optional), and one button.
class _HoldSheet extends StatefulWidget {
  const _HoldSheet({required this.title, required this.body, required this.confirm});

  final String title;
  final String body;
  final String confirm;

  @override
  State<_HoldSheet> createState() => _HoldSheetState();
}

class _HoldSheetState extends State<_HoldSheet> {
  final _label = TextEditingController();

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(_label.text.trim());

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return FormSheet(
      header: SheetHeader(title: widget.title, closeLabel: t.cancel),
      action: FilledButton(key: const Key('hold.confirm'), onPressed: _done, child: Text(widget.confirm)),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(widget.body, style: const TextStyle(fontSize: 14, height: 1.6, color: HisbahColors.inkMuted)),
        ),
        MoreField(
          fieldKey: 'hold.label',
          label: t.holdLabel,
          hint: t.holdLabelHint,
          controller: _label,
          action: TextInputAction.done,
          onSubmitted: _done,
        ),
      ],
    );
  }
}

/// «مسح»: the screen's primary action while the cart is empty, then secondary (hi-fi M-02).
class _ScanButton extends StatelessWidget {
  const _ScanButton({required this.filled, required this.label, required this.a11y, required this.onPressed});

  final bool filled;
  final String label;
  final String a11y;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [const Icon(Icons.crop_free, size: 22), const SizedBox(width: 8), Text(label)],
    );
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    return Semantics(
      label: a11y,
      button: true,
      excludeSemantics: true,
      child: filled
          ? FilledButton(
              key: const Key('cart.scan'),
              onPressed: onPressed,
              style: FilledButton.styleFrom(shape: shape, padding: EdgeInsets.zero),
              child: child,
            )
          : OutlinedButton(
              key: const Key('cart.scan'),
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                shape: shape,
                padding: EdgeInsets.zero,
                side: const BorderSide(color: HisbahColors.primary, width: 1.5),
                backgroundColor: HisbahColors.surface,
              ),
              child: child,
            ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return LineCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
        child: Column(
          children: [
            const Icon(Icons.crop_free, size: 44, color: HisbahColors.primary),
            const SizedBox(height: 10),
            Text(t.cartEmptyTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
              t.cartEmptyBody,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, height: 1.6, color: HisbahColors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}
