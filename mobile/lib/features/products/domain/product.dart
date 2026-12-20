import '../../../core/money/fixed_point.dart';

/// A product as returned by the v1 product endpoints (docs/api/products.http, US-0401).
/// Money stays a decimal string exactly as the API sends it (never a double).
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.barcode,
    required this.sellingPrice,
    required this.costPrice,
    required this.currentStock,
    required this.minimumStock,
    required this.isLowStock,
    required this.isActive,
    this.unit = ProductUnit.piece,
    this.packSize,
    this.packPrice,
    this.caseSize,
    this.barcodes = const [],
    this.imageUrl,
    this.deletable = false,
    this.genericName,
    this.size,
    this.color,
    this.groupId,
    this.category,
    this.season,
    this.regularPrice,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String? ?? '',
    barcode: json['barcode'] as String?,
    unit: ProductUnit.fromApi(json['unit']),
    sellingPrice: json['selling_price'] as String? ?? '0.00',
    costPrice: json['cost_price'] as String?,
    currentStock: Quantity.parse(json['current_stock'] ?? 0),
    minimumStock: Quantity.parse(json['minimum_stock'] ?? 5),
    isLowStock: json['is_low_stock'] as bool? ?? false,
    isActive: json['status'] == 'active',
    packSize: (json['pack_size'] as num?)?.toInt(),
    packPrice: json['pack_price'] as String?,
    caseSize: (json['case_size'] as num?)?.toInt(),
    barcodes: [for (final code in json['barcodes'] as List<dynamic>? ?? const []) '$code'],
    imageUrl: json['image_url'] as String?,
    deletable: json['deletable'] == true,
    genericName: json['generic_name'] as String?,
    size: json['size'] as String?,
    color: json['color'] as String?,
    groupId: (json['group_id'] as num?)?.toInt(),
    category: json['category'] as String?,
    season: json['season'] as String?,
    regularPrice: json['regular_price'] as String?,
  );

  /// The same shape [Product.fromJson] reads: a held cart keeps its products on the phone this way.
  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'barcode': barcode,
    'unit': unit.apiValue,
    'selling_price': sellingPrice,
    'cost_price': costPrice,
    'current_stock': currentStock.format(unit),
    'minimum_stock': minimumStock.format(unit),
    'is_low_stock': isLowStock,
    'status': isActive ? 'active' : 'inactive',
    'pack_size': packSize,
    'pack_price': packPrice,
    'case_size': caseSize,
    'barcodes': barcodes,
    'image_url': imageUrl,
    'generic_name': genericName,
    'size': size,
    'color': color,
    'group_id': groupId,
    'category': category,
    'season': season,
    'regular_price': regularPrice,
  };

  final int id;
  final String name;
  final String? barcode;

  /// 2.0: a medicine's active ingredient (المادة الفعالة).
  final String? genericName;

  /// 2.0: a clothing item's size and colour; all the sizes and colours of one model share [groupId].
  final String? size;
  final String? color;
  final int? groupId;

  bool get isVariant => groupId != null;

  /// Clothing (2026-12-19): the shop's section (رجالي، نسائي…) and season (صيفي، شتوي…).
  final String? category;
  final String? season;

  /// The price before an end-of-season markdown (تصفية); null when the item is not marked down.
  final String? regularPrice;

  bool get isMarkedDown => regularPrice != null;

  /// The shared catalog item's photo (set by the platform admin), or null.
  final String? imageUrl;

  /// Extra barcodes: other flavours or colours sold as this product (one price, one stock).
  final List<String> barcodes;

  /// `piece` or `kg` (CR-13 modified). Prices and quantities are in this unit.
  final ProductUnit unit;

  /// e.g. `"6.50"` (ILS) per [unit].
  final String sellingPrice;
  final String? costPrice;

  /// Exact quantities in [unit]: whole pieces, or kg to the gram (doc 15 §4).
  final Quantity currentStock;
  final Quantity minimumStock;

  /// `current_stock <= minimum_stock` (US-0403), computed by the server.
  final bool isLowStock;
  final bool isActive;

  /// Wholesale carton (piece products only): [packSize] pieces for [packPrice]. Stock stays in pieces.
  final int? packSize;
  final String? packPrice;

  /// Cartons in the big case (طرد) the supplier delivers, as last received; null when it never came
  /// by the case. Only the goods screens use it: the till sells pieces and cartons.
  final int? caseSize;

  /// Sent with GET /products/{id} to owners and managers: nothing refers to the product (no sale,
  /// purchase, return or adjustment), so it may be deleted for good instead of only stopped.
  final bool deletable;

  Money get price => Money.parse(sellingPrice);

  bool get isWeighed => unit == ProductUnit.kg;

  bool get hasPack => packSize != null && packPrice != null;

  /// The price of one whole carton.
  Money get packMoney => Money.parse(packPrice ?? '0');

  /// Whole cartons on hand and the pieces left over (50 pieces, 24 a carton → (2, 2)). Null for a
  /// product without a carton, and below zero, where a carton count means nothing.
  (int, int)? get cartonsOnHand {
    final size = packSize;
    if (!hasPack || size == null || size < 1 || currentStock.isNegative || !currentStock.isWhole) return null;
    final pieces = currentStock.milli ~/ 1000;
    return (pieces ~/ size, pieces % size);
  }
}
