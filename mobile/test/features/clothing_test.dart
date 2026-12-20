import 'package:flutter_test/flutter_test.dart';
import 'package:barcode/barcode.dart';
import 'package:smartshop/core/money/fixed_point.dart';
import 'package:smartshop/features/clothing/application/exchange.dart';
import 'package:smartshop/features/clothing/application/label_painter.dart';
import 'package:smartshop/features/clothing/domain/clothing.dart';
import 'package:smartshop/features/products/domain/product.dart';

/// One size × colour of a clothing model, as the server sends it.
Product row(int id, {int? group, String? size, String? color, String stock = '3', String price = '120.00', String? regular, String base = 'بنطلون جينز'}) =>
    Product.fromJson({
      'id': id,
      'name': [base, ?size, ?color].join(' '),
      'barcode': '20${id.toString().padLeft(10, '0')}0',
      'unit': 'piece',
      'selling_price': price,
      'regular_price': regular,
      'cost_price': '75.00',
      'current_stock': stock,
      'minimum_stock': '1',
      'is_low_stock': false,
      'status': 'active',
      'size': size,
      'color': color,
      'group_id': group,
      'category': 'رجالي',
      'season': 'كل المواسم',
      'created_at': '2026-12-19T08:00:00.000000Z',
      'updated_at': '2026-12-19T08:00:00.000000Z',
    });

void main() {
  group('sizes', () {
    test('letters small to large, then numbers, then whatever was typed', () {
      final sizes = ['XL', '32', 'S', 'حرّ', '30', 'M', 'XXL', '4'];
      sizes.sort(compareSizes);
      expect(sizes, ['S', 'M', 'XL', 'XXL', '4', '30', '32', 'حرّ']);
    });
  });

  group('a model as a grid', () {
    final rows = [
      row(12, group: 10, size: '32', color: 'أسود', stock: '0'),
      row(10, group: 10, size: '30', color: 'أزرق'),
      row(11, group: 10, size: '32', color: 'أزرق', stock: '2'),
      row(13, group: 10, size: '30', color: 'أسود', stock: '-1'),
    ];

    test('sizes across in shelf order, colours down as they came, the name without size/colour', () {
      final model = ClothingModel.of(rows);
      expect(model.groupId, 10);
      expect(model.name, 'بنطلون جينز');
      expect(model.sizes, ['30', '32']);
      expect(model.colors, ['أسود', 'أزرق']);
      expect(model.at('32', 'أزرق')!.id, 11);
      expect(model.at('34', 'أزرق'), isNull);
      expect(model.first.id, 10);
    });

    test('pieces count only what is on the shelf (a sold-out or negative size adds nothing)', () {
      expect(ClothingModel.of(rows).pieces, 5);
    });

    test('a model is on sale when any of its sizes is', () {
      expect(ClothingModel.of(rows).isMarkedDown, isFalse);
      expect(ClothingModel.of([...rows, row(14, group: 10, size: '34', color: 'أزرق', price: '96.00', regular: '120.00')]).isMarkedDown, isTrue);
    });
  });

  test('search results fold a model into one entry, in the order they came; plain items stay', () {
    final scarf = row(30, base: 'شال صوف');
    final folded = foldModels([
      row(11, group: 10, size: '32', color: 'أزرق'),
      scarf,
      row(21, group: 20, size: 'M', base: 'قميص'),
      row(10, group: 10, size: '30', color: 'أزرق'),
    ]);
    expect(folded, hasLength(3));
    expect((folded[0] as ClothingModel).rows.map((p) => p.id), [11, 10]);
    expect(folded[1], same(scarf));
    expect((folded[2] as ClothingModel).groupId, 20);
  });

  test('the report reads slow models, sold-out sizes and best sellers by size', () {
    final report = ClothingReport.fromJson({
      'slow_days': 60,
      'slow_cost_value': '3816.00',
      'slow': [
        {'group_id': 7, 'name': 'جاكيت جلد', 'category': 'رجالي', 'pieces': 12, 'on_sale': false, 'days': 80, 'cost_value': '1920.00'},
      ],
      'broken': [
        {'group_id': 1, 'name': 'بنطلون جينز سليم', 'pieces': 30, 'on_sale': false, 'sold': 21, 'out': ['32 أزرق']},
      ],
      'top': [
        {
          'group_id': 2,
          'name': 'تيشيرت',
          'pieces': 40,
          'on_sale': true,
          'sold': 38,
          'sizes': [
            {'size': 'M', 'sold': 15},
            {'size': 'L', 'sold': 12},
          ],
        },
      ],
    });
    expect(report.isEmpty, isFalse);
    expect(report.slow.single.days, 80);
    expect(report.slow.single.costValue, '1920.00');
    expect(report.broken.single.out, ['32 أزرق']);
    expect(report.top.single.onSale, isTrue);
    expect(report.top.single.sizes, [('M', 15), ('L', 12)]);
  });

  test('an exchange shows what the customer still pays, or gets back', () {
    final credit = ExchangeCredit(saleId: 5, amount: Money.parse('120.00'));
    expect(credit.differenceFor(Money.parse('140.00')), Money.parse('20.00'));
    expect(credit.differenceFor(Money.parse('90.00')).isNegative, isTrue);
    expect(credit.differenceFor(Money.parse('120.00')), Money.zero);
  });

  test('labels print the shop barcode as EAN-13, anything else as Code 128', () {
    expect(symbologyFor('2000000000107').name, Barcode.ean13().name); // the shop's own (prefix 20, valid check digit)
    expect(symbologyFor('2000000000100').name, Barcode.code128().name); // wrong check digit
    expect(symbologyFor('ABC-123').name, Barcode.code128().name);
    expect(const LabelItem(name: 'x', price: Money.zero, barcode: '1', copies: 3).withCopies(5).copies, 5);
  });
}
