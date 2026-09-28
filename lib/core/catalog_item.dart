import 'meal.dart';

class CatalogItem {
  const CatalogItem(
      {required this.meal,
      required this.category,
      required this.index,
      required this.tags,
      required this.ingredients,
      required this.allergens,
      required this.minutes,
      this.available = true,
      this.prepMinutes,
      this.cookMinutes,
      this.difficulty = 'À confirmer',
      this.servings = 2,
      this.region});
  final Meal meal;
  final String category;
  final int index;
  final List<String> tags;
  final List<String> ingredients;
  final List<String> allergens;
  final int minutes;
  final bool available;
  final int? prepMinutes;
  final int? cookMinutes;
  final String difficulty;
  final int servings;
  final String? region;
}
