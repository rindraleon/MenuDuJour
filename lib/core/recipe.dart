/// A quantity is optional: never turn an unknown quantity into zero.
class RecipeIngredient {
  const RecipeIngredient(this.name, this.amount, this.unit);
  final String name;
  final double? amount;
  final String unit;

  double? scaled(int baseServings, int servings) =>
      amount == null ? null : amount! * servings / baseServings;
}

class Recipe {
  const Recipe(
      {required this.baseServings,
      required this.ingredients,
      required this.steps,
      required this.source});
  final int baseServings;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;
  final String source;
}

String formatAmount(double amount) {
  if ((amount - amount.round()).abs() < 0.0001) {
    return amount.round().toString();
  }
  return amount
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '')
      .replaceAll('.', ',');
}
