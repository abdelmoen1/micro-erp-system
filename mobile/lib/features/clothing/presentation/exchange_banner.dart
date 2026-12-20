import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money/fixed_point.dart';
import '../../../core/theme/hisbah_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../sale/application/cart_controller.dart';
import '../../sale/presentation/sale_widgets.dart';
import '../application/exchange.dart';

/// At the till during a swap: what the returned item was worth, and — once the new item is on the
/// bill — the difference the customer pays (or gets back). The cashier takes the full price at
/// payment; the returned amount was already given back in the return, so the drawer comes out right.
/// It goes away when the sale is paid (the bill empties) or with «إلغاء».
class ExchangeBanner extends ConsumerStatefulWidget {
  const ExchangeBanner({super.key});

  @override
  ConsumerState<ExchangeBanner> createState() => _ExchangeBannerState();
}

class _ExchangeBannerState extends ConsumerState<ExchangeBanner> {
  bool _hadItems = false;

  @override
  Widget build(BuildContext context) {
    final credit = ref.watch(exchangeCreditProvider);
    final cart = ref.watch(cartControllerProvider);
    if (credit == null) {
      _hadItems = false;
      return const SizedBox.shrink();
    }
    // The new item was sold: the bill went from something to nothing.
    if (_hadItems && cart.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(exchangeCreditProvider.notifier).clear();
      });
    }
    _hadItems = !cart.isEmpty;

    final t = AppLocalizations.of(context);
    final diff = credit.differenceFor(cart.total);
    final String line;
    if (cart.isEmpty) {
      line = t.cloExchangePick;
    } else if (diff.isNegative) {
      line = t.cloExchangeGiveBack(shekel(Money.cents(-diff.cents)));
    } else {
      line = t.cloExchangeTake(shekel(diff));
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: ToneCard(
        key: const Key('exchange.banner'),
        tone: StatusTone.info,
        icon: Icons.swap_horiz_rounded,
        title: t.cloExchangeCredit(credit.saleId, shekel(credit.amount)),
        children: [
          Text(line, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: HisbahColors.ink)),
          Text(t.cloExchangeHow, style: const TextStyle(fontSize: 13, color: HisbahColors.inkMuted)),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              key: const Key('exchange.cancel'),
              onPressed: () => ref.read(exchangeCreditProvider.notifier).clear(),
              child: Text(t.cloExchangeDone),
            ),
          ),
        ],
      ),
    );
  }
}
