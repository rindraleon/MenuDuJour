import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/meal.dart';
import '../core/shopping_quantity.dart';

class LocalRepository {
  LocalRepository(this.preferences);
  final SharedPreferences preferences;
  static Future<LocalRepository> open() async =>
      LocalRepository(await SharedPreferences.getInstance());

  Map<String, List<Meal>> readMenus() {
    final raw = preferences.getString('menus_v1');
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final valid = <String, List<Meal>>{};
      for (final entry in decoded.entries) {
        try {
          final items = entry.value as List;
          if (items.length != 3) continue;
          final meals = items
              .map((item) =>
                  Meal.fromJson(Map<String, dynamic>.from(item as Map)))
              .toList();
          if (meals.every((meal) => meal.name.trim().isNotEmpty)) {
            valid[entry.key] = meals;
          }
        } catch (_) {
          // Ignore uniquement la date illisible, sans perdre les autres menus.
        }
      }
      return valid;
    } catch (_) {
      return {};
    }
  }

  Future<void> saveMenus(Map<String, List<Meal>> menus) =>
      preferences.setString(
        'menus_v1',
        jsonEncode(menus.map((key, meals) =>
            MapEntry(key, meals.map((meal) => meal.toJson()).toList()))),
      );
  Set<String> readFavorites() =>
      preferences.getStringList('favorites_v1')?.toSet() ?? {};
  Future<void> saveFavorites(Set<String> names) =>
      preferences.setStringList('favorites_v1', names.toList());
  Set<String> readChecked() =>
      preferences.getStringList('checked_v1')?.toSet() ?? {};
  Future<bool> saveChecked(Set<String> names) =>
      preferences.setStringList('checked_v1', names.toList());
  Set<String> readShopping() =>
      preferences.getStringList('shopping_v1')?.toSet() ?? {};
  Future<void> saveShopping(Set<String> names) =>
      preferences.setStringList('shopping_v1', names.toList());
  Map<String, ShoppingQuantity> readShoppingQuantities() {
    try {
      final raw = preferences.getString('shopping_quantities_v1');
      if (raw == null) return {};
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, ShoppingQuantity>{};
      for (final entry in decoded.entries) {
        try {
          final value = ShoppingQuantity.fromJson(
              Map<String, dynamic>.from(entry.value as Map));
          if (value.amount > 0 &&
              value.amount.isFinite &&
              value.unit.isNotEmpty) {
            result[entry.key] = value;
          }
        } catch (_) {/* Preserve other valid entries. */}
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> saveShoppingQuantities(Map<String, ShoppingQuantity> values) =>
      preferences.setString(
          'shopping_quantities_v1',
          jsonEncode(
              values.map((key, value) => MapEntry(key, value.toJson()))));
}
