import '../../products/domain/product.dart';

// 2.0 clothing shops (2026-12-19). A model (موديل) is every product that shares a group: one row
// per size and colour, each with its own barcode, price and stock. These helpers turn those rows
// back into the model a shopkeeper thinks in: a grid of sizes across and colours down.

/// The usual order of sizes on a shelf: letters small to large, then numbers low to high, then
/// whatever the shop typed, in the order it came.
int compareSizes(String a, String b) {
  const letters = ['XXS', 'XS', 'S', 'M', 'L', 'XL', 'XXL', '2XL', '3XL', '4XL', '5XL'];
  final ia = letters.indexOf(a.toUpperCase());
  final ib = letters.indexOf(b.toUpperCase());
  if (ia >= 0 && ib >= 0) return ia.compareTo(ib);
  if (ia >= 0) return -1;
  if (ib >= 0) return 1;
  final na = num.tryParse(a);
  final nb = num.tryParse(b);
  if (na != null && nb != null) return na.compareTo(nb);
  if (na != null) return -1;
  if (nb != null) return 1;
  return a.compareTo(b);
}

/// One clothing model as a grid. [sizes] run across, [colors] down; a model with only sizes (or
/// only colours) has a single empty-named row (or column).
class ClothingModel {
  ClothingModel._(this.groupId, this.name, this.rows, this.sizes, this.colors);

  /// [rows] are the model's products (any order). [name] is the model's name without size/colour.
  factory ClothingModel.of(List<Product> rows) {
    final sizes = <String>{for (final p in rows) p.size ?? ''}.toList()..sort(compareSizes);
    final colors = <String>[];
    for (final p in rows) {
      final c = p.color ?? '';
      if (!colors.contains(c)) colors.add(c);
    }
    final first = rows.reduce((a, b) => a.id < b.id ? a : b);
    return ClothingModel._(first.groupId ?? first.id, baseName(first), rows, sizes, colors);
  }

  final int groupId;
  final String name;
  final List<Product> rows;
  final List<String> sizes;
  final List<String> colors;

  Product? at(String size, String color) {
    for (final p in rows) {
      if ((p.size ?? '') == size && (p.color ?? '') == color) return p;
    }
    return null;
  }

  Product get first => rows.reduce((a, b) => a.id < b.id ? a : b);

  /// Pieces on the shelf across every size and colour.
  int get pieces => rows.fold(0, (sum, p) => sum + (p.currentStock.milli > 0 ? p.currentStock.milli ~/ 1000 : 0));

  bool get isMarkedDown => rows.any((p) => p.isMarkedDown);

  /// The model's name: the product's name less its own size and colour at the end.
  static String baseName(Product p) {
    final label = [p.size, p.color].whereType<String>().where((s) => s.isNotEmpty).join(' ');
    if (label.isNotEmpty && p.name.endsWith(' $label')) return p.name.substring(0, p.name.length - label.length - 1).trim();
    return p.name;
  }
}

/// Search results with a clothing model's rows folded into one entry, in the order they came.
/// A product that is not part of a model stays as it is.
List<Object> foldModels(List<Product> results) {
  final out = <Object>[];
  final seen = <int, List<Product>>{};
  for (final p in results) {
    final group = p.groupId;
    if (group == null) {
      out.add(p);
      continue;
    }
    final rows = seen[group];
    if (rows == null) {
      final list = [p];
      seen[group] = list;
      out.add(list);
    } else {
      rows.add(p);
    }
  }
  return [for (final entry in out) entry is List<Product> ? ClothingModel.of(entry) : entry];
}

/// GET /clothing/report.
class ClothingReport {
  const ClothingReport({required this.slowDays, required this.slow, required this.slowCostValue, required this.broken, required this.top});

  factory ClothingReport.fromJson(Map<String, dynamic> json) {
    List<ReportModel> list(String key) => [
      for (final row in json[key] as List<dynamic>? ?? const []) ReportModel.fromJson(row as Map<String, dynamic>),
    ];
    return ClothingReport(
      slowDays: (json['slow_days'] as num?)?.toInt() ?? 60,
      slow: list('slow'),
      slowCostValue: json['slow_cost_value'] as String? ?? '0.00',
      broken: list('broken'),
      top: list('top'),
    );
  }

  final int slowDays;
  final List<ReportModel> slow;
  final String slowCostValue;
  final List<ReportModel> broken;
  final List<ReportModel> top;

  bool get isEmpty => slow.isEmpty && broken.isEmpty && top.isEmpty;
}

class ReportModel {
  const ReportModel({
    required this.groupId,
    required this.name,
    required this.pieces,
    required this.onSale,
    this.category,
    this.days,
    this.costValue,
    this.sold,
    this.out = const [],
    this.sizes = const [],
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) => ReportModel(
    groupId: (json['group_id'] as num).toInt(),
    name: json['name'] as String? ?? '',
    category: json['category'] as String?,
    pieces: (json['pieces'] as num?)?.toInt() ?? 0,
    onSale: json['on_sale'] == true,
    days: (json['days'] as num?)?.toInt(),
    costValue: json['cost_value'] as String?,
    sold: (json['sold'] as num?)?.toInt(),
    out: [for (final o in json['out'] as List<dynamic>? ?? const []) '$o'],
    sizes: [
      for (final s in json['sizes'] as List<dynamic>? ?? const [])
        ((s as Map<String, dynamic>)['size'] as String? ?? '', (s['sold'] as num?)?.toInt() ?? 0),
    ],
  );

  final int groupId;
  final String name;
  final String? category;
  final int pieces;
  final bool onSale;

  /// Slow models: days without a sale, and the money they hold at cost.
  final int? days;
  final String? costValue;

  /// Broken sizes and best sellers: pieces sold in the last 30 days.
  final int? sold;

  /// Broken sizes: the sizes/colours sold out.
  final List<String> out;

  /// Best sellers: pieces sold by size, most first.
  final List<(String, int)> sizes;
}
