/// A line on the receipt.
///
/// JSON shape (API `data.items`, saved history): `{"key", "name", "price"}`.
/// [price] keeps the JSON number as received (int or double): the item card
/// prints it as is (`$33.0` vs `$33`). An item deleted in the editor stays in
/// the list with price 0 so assignment indexes don't shift ([isRemoved]).
///
/// No `==` override: the bill finds an item's index by identity.
class ReceiptItem {
  const ReceiptItem(
      {required this.key, required this.name, required this.price});

  factory ReceiptItem.fromJson(Map<String, dynamic> json) => ReceiptItem(
        // Only used to number new items; tolerate a receipt without keys.
        key: (json['key'] as num?)?.toInt() ?? 0,
        name: json['name'] as String,
        price: json['price'] as num,
      );

  final int key;
  final String name;
  final num price;

  bool get isRemoved => price == 0;

  Map<String, dynamic> toJson() => {'key': key, 'name': name, 'price': price};

  ReceiptItem copyWith({String? name, num? price}) => ReceiptItem(
      key: key, name: name ?? this.name, price: price ?? this.price);
}
