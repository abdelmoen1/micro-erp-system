import '../../../core/money/fixed_point.dart';
import '../../products/domain/product.dart';

/// `catch_up`: the store is back after a time without the app (goods, count, debts, the gap's
/// sales); `routine`: just the count.
enum CountKind {
  catchUp('catch_up'),
  routine('routine');

  const CountKind(this.apiValue);

  final String apiValue;

  static CountKind fromApi(Object? value) => value == 'routine' ? routine : catchUp;
}

/// How the shortage was booked when the count closed.
enum CountSettlement {
  /// One paid cash sale for the gap.
  sales,

  /// The count's corrections only (damaged, missing).
  loss;

  static CountSettlement? fromApi(Object? value) => switch (value) {
    'sales' => sales,
    'loss' => loss,
    _ => null,
  };
}

/// A full shop count (GET /stock-counts/{id}).
class StockCount {
  const StockCount({
    required this.id,
    required this.kind,
    required this.isOpen,
    this.gapSince,
    this.goodsDone = false,
    this.debtsDone = false,
    this.settlement,
    this.salesDate,
    this.invoiceId,
    this.soldValue,
    this.createdAt,
  });

  factory StockCount.fromJson(Map<String, dynamic> json) => StockCount(
    id: (json['id'] as num).toInt(),
    kind: CountKind.fromApi(json['kind']),
    isOpen: json['status'] != 'closed',
    gapSince: DateTime.tryParse(json['gap_since'] as String? ?? ''),
    goodsDone: json['goods_done'] == true,
    debtsDone: json['debts_done'] == true,
    settlement: CountSettlement.fromApi(json['settlement']),
    salesDate: DateTime.tryParse(json['sales_date'] as String? ?? ''),
    invoiceId: (json['invoice_id'] as num?)?.toInt(),
    soldValue: json['sold_value'] == null ? null : Money.parse(json['sold_value'] as String),
    createdAt: DateTime.tryParse(json['created_at'] as String? ?? '')?.toLocal(),
  );

  final int id;
  final CountKind kind;
  final bool isOpen;

  /// The last sale the app had before the gap (local date).
  final DateTime? gapSince;
  final bool goodsDone;
  final bool debtsDone;
  final CountSettlement? settlement;
  final DateTime? salesDate;

  /// The gap's sale, once the count closed as sales.
  final int? invoiceId;
  final Money? soldValue;
  final DateTime? createdAt;
}

/// The count's totals: progress, and the shortage and overage at today's selling price.
class CountSummary {
  const CountSummary({
    required this.counted,
    required this.products,
    required this.shortageValue,
    required this.shortageCost,
    required this.overageValue,
    required this.shortageLines,
    required this.overageLines,
    required this.missingCost,
  });

  factory CountSummary.fromJson(Map<String, dynamic> json) => CountSummary(
    counted: (json['counted'] as num?)?.toInt() ?? 0,
    products: (json['products'] as num?)?.toInt() ?? 0,
    shortageValue: Money.parse(json['shortage_value'] as String? ?? '0'),
    shortageCost: Money.parse(json['shortage_cost'] as String? ?? '0'),
    overageValue: Money.parse(json['overage_value'] as String? ?? '0'),
    shortageLines: (json['shortage_lines'] as num?)?.toInt() ?? 0,
    overageLines: (json['overage_lines'] as num?)?.toInt() ?? 0,
    missingCost: (json['missing_cost'] as num?)?.toInt() ?? 0,
  );

  final int counted;

  /// The store's active products.
  final int products;
  final Money shortageValue;
  final Money shortageCost;
  final Money overageValue;
  final int shortageLines;
  final int overageLines;

  /// Shortage lines whose product has no cost price (left out of [shortageCost]).
  final int missingCost;

  /// Counted over active products, 0…1 (a counted product made inactive since can pass 1).
  double get progress => products == 0 ? 0 : (counted / products).clamp(0, 1).toDouble();
}

/// One counted product: the stock before, what was on the shelf, and the change it made.
class CountLine {
  const CountLine({
    required this.productId,
    required this.name,
    required this.unit,
    required this.stockBefore,
    required this.counted,
    required this.difference,
    required this.value,
    this.treatment,
  });

  factory CountLine.fromJson(Map<String, dynamic> json) => CountLine(
    productId: (json['product_id'] as num).toInt(),
    name: json['name'] as String? ?? '',
    unit: ProductUnit.fromApi(json['unit']),
    stockBefore: Quantity.parse(json['stock_before'] ?? '0'),
    counted: Quantity.parse(json['counted'] ?? '0'),
    difference: Quantity.parse(json['difference'] ?? '0'),
    value: Money.parse(json['value'] as String? ?? '0'),
    treatment: json['treatment'] as String?,
  );

  final int productId;
  final String name;
  final ProductUnit unit;
  final Quantity stockBefore;
  final Quantity counted;

  /// Every correction the count made, added up: below zero is a shortage.
  final Quantity difference;

  /// The change at today's selling price (always positive).
  final Money value;

  /// `sold` or `loss` once closed.
  final String? treatment;

  bool get isShortage => difference.isNegative;

  /// The quantity missing or found, without its sign.
  Quantity get moved => difference.isNegative ? Quantity.zero - difference : difference;
}

/// A count with its totals and, on the detail, the products whose stock changed.
class CountState {
  const CountState({required this.count, required this.summary, this.differences = const []});

  factory CountState.fromJson(Map<String, dynamic> json) => CountState(
    count: StockCount.fromJson(json['stock_count'] as Map<String, dynamic>),
    summary: CountSummary.fromJson(json['summary'] as Map<String, dynamic>? ?? const {}),
    differences: [
      for (final row in json['differences'] as List? ?? const []) CountLine.fromJson(row as Map<String, dynamic>),
    ],
  );

  final StockCount count;
  final CountSummary summary;
  final List<CountLine> differences;

  List<CountLine> get shortages => differences.where((l) => l.isShortage).toList();
  List<CountLine> get overages => differences.where((l) => !l.isShortage).toList();
}

/// GET /stock-counts/current: the open count, and how long the store went without a sale.
class CountStatus {
  const CountStatus({this.open, this.idleDays, this.suggestCatchUp = false, this.lastSaleAt});

  factory CountStatus.fromJson(Map<String, dynamic> json) => CountStatus(
    open: json['stock_count'] == null ? null : CountState.fromJson(json),
    idleDays: (json['idle_days'] as num?)?.toInt(),
    suggestCatchUp: json['suggest_catch_up'] == true,
    lastSaleAt: DateTime.tryParse(json['last_sale_at'] as String? ?? '')?.toLocal(),
  );

  final CountState? open;
  final int? idleDays;
  final bool suggestCatchUp;
  final DateTime? lastSaleAt;
}

/// Which products the count screen lists.
enum CountFilter { pending, counted, diff }

/// A product to count, with its line once counted.
class CountRow {
  const CountRow({required this.product, this.line});

  factory CountRow.fromJson(Map<String, dynamic> json) => CountRow(
    product: Product.fromJson(json['product'] as Map<String, dynamic>),
    line: json['line'] == null ? null : CountLine.fromJson(json['line'] as Map<String, dynamic>),
  );

  final Product product;
  final CountLine? line;
}

class CountPage {
  const CountPage({required this.rows, required this.page, required this.lastPage, required this.total});

  final List<CountRow> rows;
  final int page;
  final int lastPage;
  final int total;

  bool get hasMore => page < lastPage;
}

/// The answer to one count: the line, the product with its new stock, the count's totals.
class CountResult {
  const CountResult({required this.line, required this.product, required this.summary});

  final CountLine line;
  final Product product;
  final CountSummary summary;
}
