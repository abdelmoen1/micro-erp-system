import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/api/idempotency_key_store.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../customers/presentation/record_payment_screen.dart';
import '../../goods/domain/goods.dart';
import '../../goods/presentation/goods_flow.dart';
import '../../products/data/product_repository.dart';
import '../../products/domain/product.dart';
import '../../sale/application/cart_controller.dart';
import '../../shell/app_shell.dart' show AppTab;
import '../domain/assistant.dart';

/// What became of a confirmed card.
sealed class RunResult {
  const RunResult();
}

final class RunDone extends RunResult {
  const RunDone(this.detail, {this.leaveChat = false});

  final String detail;

  /// The till now holds the sale: close the chat so the cashier finishes it there.
  final bool leaveChat;
}

final class RunCancelled extends RunResult {
  const RunCancelled();
}

final class RunFailed extends RunResult {
  const RunFailed(this.reason);

  final String reason;
}

/// Does a confirmed card with the same repositories the screens use, so offline queueing, the
/// phone's stock and the server's rules (roles, no negative sales) behave as if done by hand.
class AssistantActionRunner {
  AssistantActionRunner(this._ref);

  final WidgetRef _ref;

  Future<RunResult> run(BuildContext context, AssistantAction action) async {
    final t = AppLocalizations.of(context);
    final p = action.payload;
    try {
      switch (action.type) {
        case AssistantActionType.sale:
          return await _sale(context, t, p);
        case AssistantActionType.updateProduct:
          final changes = Map<String, Object?>.from(p['changes'] as Map? ?? const {});
          final product = await _products.update(_int(p['product_id']), changes);
          await _cache(product);
          return RunDone(product.name);
        case AssistantActionType.adjustStock:
          final product = await _products.product(_int(p['product_id']));
          final after = await _ref
              .read(stockRepositoryProvider)
              .addStock(product, quantity: '${p['quantity']}', reason: '${p['reason'] ?? ''}', operationId: action.id);
          await _cache(after);
          return RunDone('${after.name}: ${after.currentStock.format(after.unit)}');
        case AssistantActionType.addProduct:
          final product = await _products.create(
            NewProduct(
              name: '${p['name']}',
              unit: ProductUnit.fromApi(p['unit']),
              sellingPrice: '${p['selling_price']}',
              costPrice: _text(p['cost_price']),
              currentStock: _text(p['current_stock']) ?? '0',
              barcode: _text(p['barcode']),
              genericName: _text(p['generic_name']),
            ),
          );
          await _cache(product);
          return RunDone('${product.name} (#${product.id})');
        case AssistantActionType.addCustomer:
          final customer = await _ref.read(customerRepositoryProvider).create(name: '${p['name']}', phone: '${p['phone']}');
          return RunDone('${customer.name} (#${customer.id})');
        case AssistantActionType.addDebt:
          await _ref
              .read(customerRepositoryProvider)
              .recordLegacyDebt(
                customerId: _int(p['customer_id']),
                amount: Money.parse('${p['amount']}'),
                idempotencyKey: action.id,
                note: _text(p['note']),
              );
          return RunDone('${p['customer_name'] ?? ''} ${p['amount']}');
        case AssistantActionType.recordPayment:
          return await _payment(context, t, p);
        case AssistantActionType.addBatch:
          await _products.addBatch(_int(p['product_id']), expiryDate: '${p['expiry_date']}', quantity: '${p['quantity']}');
          return RunDone('${p['expiry_date']}');
        case AssistantActionType.addVariants:
          final group = await _products.addVariants(
            _int(p['product_id']),
            sizes: _strings(p['sizes']),
            colors: _strings(p['colors']),
          );
          return RunDone('${group.length}');
        case AssistantActionType.goodsReceipt:
          // The goods screen, filled in: barcodes and prices are checked there and it is saved as usual.
          final saved = await openGoodsFlow(context, prefill: GoodsPrefill.fromAssistant(p));
          return saved ? RunDone(t.asGoodsSaved) : const RunCancelled();
        case AssistantActionType.unknown:
          return RunFailed(t.formFailed);
      }
    } on ValidationFailed catch (failure) {
      return RunFailed(failure.fieldErrors.values.expand((e) => e).firstOrNull ?? failure.message ?? t.formFailed);
    } on ApiFailure catch (failure) {
      return RunFailed(switch (failure) {
        Forbidden() => t.prodViewOnly,
        NetworkFailure() => t.formNetwork,
        _ => failure.message ?? t.formFailed,
      });
    } on FormatException {
      return RunFailed(t.formFailed);
    }
  }

  ProductRepository get _products => _ref.read(productRepositoryProvider);

  /// The till: every item at the quantity asked, added to what the cart already holds. A line the
  /// shelf cannot cover is left out and named.
  Future<RunResult> _sale(BuildContext context, AppLocalizations t, Map<String, dynamic> p) async {
    final cart = _ref.read(cartControllerProvider.notifier);
    final missing = <String>[];
    var added = 0;
    for (final row in p['items'] as List<dynamic>? ?? const []) {
      final item = Map<String, dynamic>.from(row as Map);
      final product = await _products.product(_int(item['product_id']));
      final wanted = Quantity.parse('${item['quantity']}');
      final now = _ref.read(cartControllerProvider).lineFor(product.id)?.quantity ?? Quantity.zero;
      if (cart.setQuantity(product, now + wanted) == CartChange.done) {
        added++;
      } else {
        missing.add(product.name);
      }
    }
    if (added == 0) return RunFailed(missing.join('، '));
    if (context.mounted) GoRouter.of(context).go(AppTab.pos.path);
    final customer = p['customer_name'] as String?;
    final note = [
      t.asSaleInCart,
      if (customer != null && customer.isNotEmpty) t.asCustomerAtCheckout(customer),
      if (missing.isNotEmpty) missing.join('، '),
    ].join(' ');
    return RunDone(note, leaveChat: true);
  }

  /// The payment screen, filled in: the cashier still picks the account and confirms.
  Future<RunResult> _payment(BuildContext context, AppLocalizations t, Map<String, dynamic> p) async {
    final repo = _ref.read(customerRepositoryProvider);
    final id = _int(p['customer_id']);
    final matches = await repo.search('${p['customer_name'] ?? ''}', all: true);
    final customer = matches.where((c) => c.id == id).firstOrNull;
    if (customer == null) return RunFailed(t.formFailed);
    final summary = await repo.summary(id);
    if (!context.mounted) return const RunCancelled();
    final paid = await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute(
        builder: (_) => RecordPaymentScreen(
          customer: customer,
          remaining: summary.remaining,
          credit: summary.credit,
          initialAmount: Money.parse('${p['amount']}'),
        ),
      ),
    );
    return paid == true ? RunDone('${customer.name} ${p['amount']}') : const RunCancelled();
  }

  Future<void> _cache(Product product) async {
    final local = _ref.read(offlineReadsProvider).local;
    if (local != null && await local.available) await local.upsertProducts([product.toJson()]);
  }

  static int _int(Object? value) => value is num ? value.toInt() : int.parse('$value');

  static String? _text(Object? value) => value == null || '$value'.trim().isEmpty ? null : '$value';

  static List<String> _strings(Object? value) => [for (final v in value as List<dynamic>? ?? const []) '$v'];
}

/// A fresh id for one operation (shared with the sale and payment screens).
String newOperationId() => IdempotencyKeyStore.newUuid();
