/// What the shop sells (2.0). Picked when the store is created and changed in the store settings.
/// It only switches screens on or off: nothing is lost when it changes.
enum BusinessType {
  grocery('grocery'),
  pharmacy('pharmacy'),
  clothing('clothing'),
  cosmetics('cosmetics'),
  electronics('electronics'),
  stationery('stationery'),
  produce('produce'),
  other('other');

  const BusinessType(this.apiValue);

  final String apiValue;

  /// Older servers and cached sessions send nothing: a grocery, as before 2.0.
  static BusinessType parse(Object? value) =>
      BusinessType.values.firstWhere((t) => t.apiValue == value, orElse: () => BusinessType.grocery);

  /// Medicines and perfumes carry an expiry date and (medicines) an active ingredient.
  bool get tracksExpiry => this == BusinessType.pharmacy || this == BusinessType.cosmetics;

  /// A clothing model comes in sizes and colours, each its own product with its own stock.
  bool get sellsVariants => this == BusinessType.clothing;

  /// The active ingredient field (المادة الفعالة) is for medicines.
  bool get hasGenericName => this == BusinessType.pharmacy;
}
