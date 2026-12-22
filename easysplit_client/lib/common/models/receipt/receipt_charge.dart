/// An additional charge (service charge, tax) or a discount.
///
/// JSON shape (API `data.additional_charges` / `additional_discounts`, saved
/// history): `{"amount", "key", "name"}`. Discounts are stored **negative**.
/// [amount] keeps the JSON number as received (int or double).
class ReceiptCharge {
  const ReceiptCharge(
      {required this.key, required this.name, required this.amount});

  factory ReceiptCharge.fromJson(Map<String, dynamic> json) => ReceiptCharge(
        key: (json['key'] as num?)?.toInt() ?? 0,
        name: json['name'] as String,
        amount: json['amount'] as num,
      );

  final int key;
  final String name;
  final num amount;

  Map<String, dynamic> toJson() => {'amount': amount, 'key': key, 'name': name};

  ReceiptCharge copyWith({String? name, num? amount}) => ReceiptCharge(
      key: key, name: name ?? this.name, amount: amount ?? this.amount);
}
