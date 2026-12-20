import '../../../core/money/fixed_point.dart';
import '../../returns/domain/returns.dart';

/// Goods arrive by the carton or by weight. A carton always has a barcode; a weighed item never does.
enum GoodsKind {
  carton,
  weight;

  ProductUnit get unit => this == weight ? ProductUnit.kg : ProductUnit.piece;
}

/// One line of a delivery. Its buying and carton prices are added on the supplier step.
class GoodsLine {
  const GoodsLine({
    required this.name,
    required this.kind,
    required this.sellingPrice,
    this.productId,
    this.barcode,
    this.cartons = 0,
    this.packSize = 1,
    this.loosePieces = 0,
    this.cases = 0,
    this.caseSize = 0,
    this.kilos = Quantity.zero,
    this.buyPrice,
    this.cartonPrice,
    this.expiryDate,
  });

  /// 2.0: YYYY-MM-DD for pharmacies and perfume shops; the server starts a batch with it.
  final String? expiryDate;

  final int? productId;
  final String name;
  final String? barcode;
  final GoodsKind kind;
  final int cartons;
  final int packSize;

  /// Pieces of an opened carton, next to the whole [cartons].
  final int loosePieces;

  /// Whole cases (طرد) of [caseSize] cartons each, next to the [cartons] outside a case.
  final int cases;
  final int caseSize;
  final Quantity kilos;
  final String sellingPrice;

  /// Per case when the line came by the case ([byCase]), per carton, or per kilo for a weighed item.
  /// Null until it is typed.
  final Money? buyPrice;

  /// What a whole carton sells for, wholesale. Null until it is typed; never for a weighed item.
  final Money? cartonPrice;

  bool get isWeighed => kind == GoodsKind.weight;

  /// A carton is found by its barcode; a line the assistant filled may not have one yet.
  bool get needsBarcode => !isWeighed && (barcode == null || barcode!.trim().isEmpty);

  /// Every carton of the line, those in the cases included.
  int get allCartons => cartons + cases * caseSize;

  int get pieces => allCartons * packSize + loosePieces;

  /// Came by the case, so it is priced per case.
  bool get byCase => !isWeighed && cases > 0 && caseSize > 1;

  /// The pieces [buyPrice] pays for.
  int get _perPrice => byCase ? packSize * caseSize : packSize;

  /// A "carton" of one piece has no wholesale price.
  bool get sellsByCarton => !isWeighed && packSize > 1;

  /// Half-up like the server, which recomputes it (the total is never sent).
  Money get total {
    final price = buyPrice ?? Money.zero;
    // Loose pieces cost their share of the carton price.
    if (!isWeighed) return Money.cents((price.cents * pieces * 2 + _perPrice) ~/ (_perPrice * 2));
    return Money.cents((price.cents * kilos.milli + 500) ~/ 1000);
  }

  /// What one piece costs, for the line under the carton price.
  Money? get pieceCost {
    final price = buyPrice;
    if (price == null || isWeighed || packSize < 1) return null;
    return Money.cents((price.cents * 2 + _perPrice) ~/ (_perPrice * 2));
  }

  /// The carton sells above one piece: a lower figure is the piece price in the wrong field.
  bool get cartonPriceOk {
    if (!sellsByCarton) return true;
    final price = cartonPrice;
    return price != null && price > Money.parse(sellingPrice);
  }

  GoodsLine withPrices({Money? buy, Money? carton}) => GoodsLine(
    name: name,
    kind: kind,
    sellingPrice: sellingPrice,
    productId: productId,
    barcode: barcode,
    cartons: cartons,
    packSize: packSize,
    loosePieces: loosePieces,
    cases: cases,
    caseSize: caseSize,
    kilos: kilos,
    buyPrice: buy,
    cartonPrice: carton,
    expiryDate: expiryDate,
  );

  /// What the phone's catalog learns from this line while the delivery waits to be sent: the prices
  /// and carton the server will set (the stock moves by the queued item's effect).
  Map<String, dynamic> toLocalProduct(int id) => {
    'id': id,
    'name': name,
    'barcode': barcode,
    'unit': kind.unit.apiValue,
    'selling_price': Money.parse(sellingPrice).toApi(),
    if (pieceCost != null) 'cost_price': pieceCost!.toApi(),
    if (isWeighed && buyPrice != null) 'cost_price': buyPrice!.toApi(),
    if (sellsByCarton && cartonPrice != null) ...{'pack_size': packSize, 'pack_price': cartonPrice!.toApi()},
    if (byCase) 'case_size': caseSize,
  };

  /// The stock this line adds: pieces, or kilos for a weighed item.
  Quantity get received => isWeighed ? kilos : Quantity.whole(pieces);

  Map<String, Object?> toApi() => {
    'product_id': ?productId,
    'name': name,
    'barcode': ?barcode,
    'unit': kind.unit.apiValue,
    if (isWeighed)
      'quantity': kilos.toString()
    else ...{
      'cartons': cartons,
      'pack_size': packSize,
      if (loosePieces > 0) 'loose_pieces': loosePieces,
      if (byCase) ...{'cases': cases, 'case_size': caseSize},
    },
    if (byCase) 'case_price': buyPrice?.toApi() else 'buy_price': buyPrice?.toApi(),
    'selling_price': sellingPrice,
    if (sellsByCarton) 'carton_price': cartonPrice?.toApi(),
    'expiry_date': ?expiryDate,
  };
}

class Supplier {
  const Supplier({required this.id, required this.name, required this.balance});

  factory Supplier.fromJson(Map<String, dynamic> json) => Supplier(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String? ?? '',
    balance: Money.parse(json['balance'] as String? ?? '0'),
  );

  final int id;
  final String name;

  /// What the store still owes this supplier.
  final Money balance;
}

/// A product bought from a supplier, with everything bought of it so far.
class SupplierProduct {
  const SupplierProduct({required this.id, required this.name, required this.total});

  factory SupplierProduct.fromJson(Map<String, dynamic> json) => SupplierProduct(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String? ?? '',
    total: Money.parse(json['total'] as String? ?? '0'),
  );

  final int id;
  final String name;
  final Money total;
}

DateTime _time(Object? value) => DateTime.tryParse(value as String? ?? '')?.toLocal() ?? DateTime.now();

/// A payment to the supplier: it lowers the total owed to them.
class SupplierPayment {
  const SupplierPayment({required this.at, required this.amount, required this.method, this.by, this.accountName});

  factory SupplierPayment.fromJson(Map<String, dynamic> json) => SupplierPayment(
    at: _time(json['at']),
    amount: Money.parse(json['amount'] as String? ?? '0'),
    method: json['method'] as String? ?? 'cash',
    by: json['by'] as String?,
    accountName: (json['account'] as Map<String, dynamic>?)?['name'] as String?,
  );

  final DateTime at;
  final Money amount;
  final String method;
  final String? by;

  /// The store's account a transfer left, as it was named then; null for cash and older payments.
  final String? accountName;
}

/// One supplier: what is owed in all, the products bought, and the payments made.
class SupplierDetail {
  const SupplierDetail({required this.supplier, required this.products, required this.payments, this.returns = const []});

  factory SupplierDetail.fromJson(Map<String, dynamic> json) => SupplierDetail(
    supplier: Supplier.fromJson(json),
    products: [
      for (final row in json['products'] as List<dynamic>? ?? const [])
        SupplierProduct.fromJson(row as Map<String, dynamic>),
    ],
    payments: [
      for (final row in json['payments'] as List<dynamic>? ?? const [])
        SupplierPayment.fromJson(row as Map<String, dynamic>),
    ],
    returns: [
      for (final row in json['returns'] as List<dynamic>? ?? const [])
        PurchaseReturnRecord.fromJson(row as Map<String, dynamic>),
    ],
  );

  final Supplier supplier;
  final List<SupplierProduct> products;
  final List<SupplierPayment> payments;
  final List<PurchaseReturnRecord> returns;
}

/// One delivery of a product from the supplier.
class ProductInvoice {
  const ProductInvoice({
    required this.number,
    required this.at,
    required this.quantity,
    required this.buyPrice,
    required this.total,
    this.cartons,
    this.packSize,
    this.loosePieces = 0,
    this.by,
  });

  factory ProductInvoice.fromJson(Map<String, dynamic> json) => ProductInvoice(
    number: (json['invoice_id'] as num).toInt(),
    at: _time(json['at']),
    quantity: json['quantity'] as String? ?? '0',
    buyPrice: Money.parse(json['buy_price'] as String? ?? '0'),
    total: Money.parse(json['total'] as String? ?? '0'),
    cartons: (json['cartons'] as num?)?.toInt(),
    packSize: (json['pack_size'] as num?)?.toInt(),
    loosePieces: (json['loose_pieces'] as num?)?.toInt() ?? 0,
    by: json['by'] as String?,
  );

  final int number;
  final DateTime at;

  /// Pieces, or kg for a weighed product.
  final String quantity;

  /// Per carton, or per kilo for a weighed product.
  final Money buyPrice;
  final Money total;
  final int? cartons;
  final int? packSize;
  final int loosePieces;
  final String? by;
}

/// One product at one supplier: its invoices.
class ProductInvoices {
  const ProductInvoices({required this.weighed, required this.invoices});

  factory ProductInvoices.fromJson(Map<String, dynamic> json) => ProductInvoices(
    weighed: (json['product'] as Map<String, dynamic>)['unit'] == 'kg',
    invoices: [
      for (final row in json['invoices'] as List<dynamic>? ?? const [])
        ProductInvoice.fromJson(row as Map<String, dynamic>),
    ],
  );

  final bool weighed;
  final List<ProductInvoice> invoices;
}

/// A row of the purchases register.
class PurchaseRow {
  const PurchaseRow({
    required this.id,
    required this.supplierId,
    required this.supplierName,
    required this.total,
    required this.returned,
    required this.linesCount,
    required this.at,
    this.by,
  });

  factory PurchaseRow.fromJson(Map<String, dynamic> json) {
    final supplier = json['supplier'] as Map<String, dynamic>? ?? const {};
    return PurchaseRow(
      id: (json['id'] as num).toInt(),
      supplierId: (supplier['id'] as num?)?.toInt() ?? 0,
      supplierName: supplier['name'] as String? ?? '',
      total: Money.parse(json['total'] as String? ?? '0'),
      returned: Money.parse(json['returned_amount'] as String? ?? '0'),
      linesCount: (json['lines_count'] as num?)?.toInt() ?? 0,
      at: _time(json['at']),
      by: json['by'] as String?,
    );
  }

  final int id;
  final int supplierId;
  final String supplierName;
  final Money total;
  final Money returned;
  final int linesCount;
  final DateTime at;
  final String? by;
}

/// One line of a purchase invoice. Quantities are pieces, or kg for a weighed product.
class PurchaseLine {
  const PurchaseLine({
    required this.id,
    required this.name,
    required this.unit,
    required this.quantity,
    required this.returned,
    this.remaining,
    this.returnedValue,
    this.remainingLineValue,
    required this.buyPrice,
    required this.total,
    this.cartons,
    this.remainingCartons,
    this.loosePieces = 0,
    this.remainingLoosePieces,
    this.cases,
    this.casePrice,
  });

  factory PurchaseLine.fromJson(Map<String, dynamic> json) => PurchaseLine(
    id: (json['id'] as num).toInt(),
    name: json['item_name'] as String? ?? '',
    unit: ProductUnit.fromApi(json['unit']),
    quantity: Quantity.parse(json['quantity'] ?? '0'),
    returned: Quantity.parse(json['returned_quantity'] ?? '0'),
    remaining: json['remaining_quantity'] == null ? null : Quantity.parse(json['remaining_quantity']),
    returnedValue: json['returned_value'] == null ? null : Money.parse(json['returned_value'] as String),
    remainingLineValue: json['remaining_line_value'] == null ? null : Money.parse(json['remaining_line_value'] as String),
    buyPrice: Money.parse(json['buy_price'] as String? ?? '0'),
    total: Money.parse(json['line_total'] as String? ?? '0'),
    cartons: (json['cartons'] as num?)?.toInt(),
    remainingCartons: (json['remaining_cartons'] as num?)?.toInt(),
    loosePieces: (json['loose_pieces'] as num?)?.toInt() ?? 0,
    remainingLoosePieces: (json['remaining_loose_pieces'] as num?)?.toInt(),
    cases: (json['cases'] as num?)?.toInt(),
    casePrice: json['case_price'] == null ? null : Money.parse(json['case_price'] as String),
  );

  final int id;
  final String name;
  final ProductUnit unit;
  final Quantity quantity;
  final Quantity returned;
  final Quantity? remaining;
  final Money? returnedValue;
  final Money? remainingLineValue;

  /// Whole cases (طرد) the line came in and the price of one; null when it came by the carton.
  /// [cartons] counts the cartons in the cases too.
  final int? cases;
  final Money? casePrice;

  /// Per carton, or per kilo for a weighed product.
  final Money buyPrice;
  final Money total;
  final int? cartons;
  final int? remainingCartons;

  /// Pieces of an opened carton that came with the whole ones.
  final int loosePieces;
  final int? remainingLoosePieces;

  Quantity get returnable => remaining ?? quantity - returned;

  /// This line's share for the preview, half-up; the server's figure is the final one.
  Money valueOf(Quantity part) => Money.cents((total.cents * part.milli * 2 + quantity.milli) ~/ (quantity.milli * 2));
}

/// A purchase invoice in full.
class PurchaseDetail {
  const PurchaseDetail({required this.row, required this.lines, required this.returns});

  factory PurchaseDetail.fromJson(Map<String, dynamic> json) => PurchaseDetail(
    row: PurchaseRow.fromJson(json),
    lines: [for (final row in json['items'] as List<dynamic>? ?? const []) PurchaseLine.fromJson(row as Map<String, dynamic>)],
    returns: [
      for (final row in json['returns'] as List<dynamic>? ?? const [])
        PurchaseReturnRecord.fromJson(row as Map<String, dynamic>),
    ],
  );

  final PurchaseRow row;
  final List<PurchaseLine> lines;
  final List<PurchaseReturnRecord> returns;
}

/// The server's answer to a recorded delivery.
class GoodsReceipt {
  const GoodsReceipt({required this.supplierName, required this.total, required this.at, this.queued = false});

  factory GoodsReceipt.fromJson(Map<String, dynamic> json) => GoodsReceipt(
    supplierName: (json['supplier'] as Map<String, dynamic>)['name'] as String? ?? '',
    total: Money.parse(json['total'] as String),
    at: _time(json['at']),
  );

  final String supplierName;
  final Money total;
  final DateTime at;

  /// Saved on the phone without internet; sent by the sync when it is back.
  final bool queued;
}

/// 2.0: a delivery the assistant heard («استلمت من شركة النور 5 كراتين بيبسي…»). It only fills the
/// goods screen: the shopkeeper checks barcodes and prices there and saves it as usual.
class GoodsPrefill {
  const GoodsPrefill({this.supplierName, required this.lines});

  factory GoodsPrefill.fromAssistant(Map<String, dynamic> payload) {
    Money? money(Object? value) => value == null ? null : Money.parse('$value');
    int whole(Object? value) => value is num ? value.toInt() : int.tryParse('${value ?? ''}') ?? 0;
    final lines = <PrefilledLine>[];
    for (final row in payload['lines'] as List<dynamic>? ?? const []) {
      final item = Map<String, dynamic>.from(row as Map);
      final weighed = item['kind'] == 'weight';
      final barcode = item['barcode'] as String?;
      lines.add(
        PrefilledLine(
          line: GoodsLine(
            productId: item['product_id'] == null ? null : whole(item['product_id']),
            name: '${item['name'] ?? ''}',
            barcode: weighed || barcode == null || barcode.isEmpty ? null : barcode,
            kind: weighed ? GoodsKind.weight : GoodsKind.carton,
            sellingPrice: '${item['selling_price'] ?? '0'}',
            cartons: weighed ? 0 : whole(item['cartons']),
            packSize: weighed ? 1 : whole(item['pack_size']).clamp(1, 1 << 20),
            loosePieces: weighed ? 0 : whole(item['loose_pieces']),
            kilos: weighed ? Quantity.parse('${item['kilos'] ?? '0'}') : Quantity.zero,
          ),
          buy: money(item['buy_price']),
          carton: money(item['carton_price']),
        ),
      );
    }
    final supplier = (payload['supplier_name'] as String?)?.trim();
    return GoodsPrefill(supplierName: supplier == null || supplier.isEmpty ? null : supplier, lines: lines);
  }

  final String? supplierName;
  final List<PrefilledLine> lines;
}

/// One heard line with the prices said for it (null when not said: typed on the supplier step).
class PrefilledLine {
  const PrefilledLine({required this.line, this.buy, this.carton});

  final GoodsLine line;
  final Money? buy;
  final Money? carton;
}
