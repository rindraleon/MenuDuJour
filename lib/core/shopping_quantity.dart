class ShoppingQuantity {
  const ShoppingQuantity(this.amount, this.unit, {this.hasUnspecified = false});
  final double amount;
  final String unit;
  final bool hasUnspecified;

  Map<String, Object> toJson() =>
      {'amount': amount, 'unit': unit, 'hasUnspecified': hasUnspecified};
  factory ShoppingQuantity.fromJson(Map<String, dynamic> json) =>
      ShoppingQuantity(
        (json['amount'] as num).toDouble(),
        json['unit'] as String,
        hasUnspecified: json['hasUnspecified'] == true,
      );
}
