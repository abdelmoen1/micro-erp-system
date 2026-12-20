import 'package:flutter_test/flutter_test.dart';
import 'package:smartshop/core/money/fixed_point.dart';
import 'package:smartshop/features/assistant/domain/assistant.dart';
import 'package:smartshop/features/assistant/domain/voice_commands.dart';
import 'package:smartshop/features/goods/domain/goods.dart';

/// 2.0: short spoken answers to a card, and the goods card that fills «تسجيل بضاعة».
void main() {
  group('spoken answers', () {
    VoiceCommandKind? kind(String words) => parseVoiceCommand(words)?.kind;

    test('confirm words, with marks, hamza forms and politeness around them', () {
      for (final words in ['أكّد', 'اكد', 'تأكيد', 'تمام', 'ماشي', 'نفّذ', 'أيوه', 'تمام أكّد', 'أكد لو سمحت', 'يا حسبة أكد', 'OK']) {
        expect(kind(words), VoiceCommandKind.confirm, reason: words);
      }
    });

    test('cancel words; a «لا» beats the confirm words next to it', () {
      for (final words in ['إلغاء', 'الغي', 'ألغيها', 'لا', 'بلاش', 'لا تنفذ', 'لا، ألغي']) {
        expect(kind(words), VoiceCommandKind.cancel, reason: words);
      }
    });

    test('«الكل» answers every waiting card', () {
      expect(parseVoiceCommand('أكد الكل')!.all, isTrue);
      expect(parseVoiceCommand('ألغيهم كلهم')!.all, isTrue);
      expect(parseVoiceCommand('أكد')!.all, isFalse);
    });

    test('«وقف» ends the conversation; requests and long sentences are not answers', () {
      expect(kind('وقّف'), VoiceCommandKind.stop);
      for (final words in ['بيع 2 بيبسي', 'تمام بس خلي السعر 5', 'شو الناقص عندي؟', 'لا بدي سكر مش رز', '', 'خلاص']) {
        expect(parseVoiceCommand(words), isNull, reason: words);
      }
    });
  });

  group('goods card', () {
    test('the heard delivery becomes goods lines with their prices; a new carton still needs a barcode', () {
      final prefill = GoodsPrefill.fromAssistant({
        'supplier_name': ' شركة النور ',
        'lines': [
          {'kind': 'carton', 'product_id': 3, 'name': 'بيبسي', 'barcode': '7290001', 'cartons': 5, 'pack_size': 24, 'loose_pieces': 2, 'selling_price': '3.00', 'buy_price': '60.00', 'carton_price': '65.00'},
          {'kind': 'carton', 'product_id': null, 'name': 'شيبس', 'barcode': null, 'cartons': 30, 'pack_size': 1, 'loose_pieces': 0, 'selling_price': '2.00', 'buy_price': null, 'carton_price': null},
          {'kind': 'weight', 'product_id': null, 'name': 'جبنة', 'barcode': null, 'kilos': '2.500', 'selling_price': '28.00', 'buy_price': '20.00'},
        ],
      });

      expect(prefill.supplierName, 'شركة النور');
      final [pepsi, chips, cheese] = prefill.lines;
      expect([pepsi.line.productId, pepsi.line.cartons, pepsi.line.packSize, pepsi.line.loosePieces, pepsi.line.pieces], [3, 5, 24, 2, 122]);
      expect(pepsi.buy, Money.parse('60.00'));
      expect(pepsi.carton, Money.parse('65.00'));
      expect(pepsi.line.needsBarcode, isFalse);
      // Priced like the screen: 5 cartons and 2 of 24 pieces at 60 a carton.
      expect(pepsi.line.withPrices(buy: pepsi.buy, carton: pepsi.carton).total, Money.parse('305.00'));

      expect(chips.line.needsBarcode, isTrue);
      expect(chips.buy, isNull, reason: 'a price not said is typed on the supplier step');

      expect(cheese.line.isWeighed, isTrue);
      expect(cheese.line.needsBarcode, isFalse);
      expect(cheese.line.kilos, Quantity.parse('2.5'));
    });

    test('the goods card opens another screen, so a voice conversation hands over to it', () {
      expect(AssistantActionType.parse('goods_receipt'), AssistantActionType.goodsReceipt);
      expect(AssistantActionType.goodsReceipt.opensScreen, isTrue);
      expect(AssistantActionType.sale.opensScreen, isTrue);
      expect(AssistantActionType.updateProduct.opensScreen, isFalse);
    });
  });
}
