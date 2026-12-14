import 'dart:math';
import 'package:flutter/foundation.dart';
import '../core/meal.dart';
import '../core/recipe.dart';
import '../core/shopping_quantity.dart';
import '../data/catalog.dart';
import '../data/repository.dart';
import '../data/products.dart';

class Planner extends ChangeNotifier {
  Planner(this.repository)
      : menus = repository.readMenus(),
        favorites = repository.readFavorites(),
        shopping = repository.readShopping(),
        checked = repository.readChecked(),
        shoppingQuantities = repository.readShoppingQuantities();
  final LocalRepository repository;
  final Random _random = Random();
  final Map<String, List<Meal>> menus;
  final Set<String> favorites;
  final Set<String> shopping;
  final Set<String> checked;
  final Map<String, ShoppingQuantity> shoppingQuantities;
  bool get dark => repository.preferences.getBool('dark') ?? false;
  bool get reminders => repository.preferences.getBool('reminders') ?? false;
  int get hour => (repository.preferences.getInt('hour') ?? 17).clamp(0, 23);
  int get minute =>
      (repository.preferences.getInt('minute') ?? 30).clamp(0, 59);
  List<Meal> menu(DateTime date) =>
      menus[dateKey(date)] ??
      List.generate(3, (slot) {
        final choices = illustratedCatalog
            .where((item) => canAssignToMeal(item, slot))
            .toList();
        if (choices.isNotEmpty) {
          return choices[(date.day + date.month + slot) % choices.length].meal;
        }
        // No eligible image: retain the old data as an unshown slot.
        return malagasyMeals[slot]
            [(date.day + date.month + slot) % malagasyMeals[slot].length];
      });
  void replace(DateTime date, int index, Meal meal) {
    final next = List<Meal>.of(menu(date));
    next[index] = meal;
    menus[dateKey(date)] = next;
    notifyListeners();
    repository.saveMenus(menus);
  }

  Set<String> _recentMealNames(DateTime date) => {
        for (var offset = 1; offset <= 7; offset++)
          for (final meal
              in menus[dateKey(date.subtract(Duration(days: offset)))] ??
                  <Meal>[])
            meal.name,
      };

  Meal? _pickMeal(int slot, Set<String> excluded, Set<String> recent) {
    final choices = illustratedCatalog
        .where((item) =>
            canAssignToMeal(item, slot) && !excluded.contains(item.meal.name))
        .toList();
    if (choices.isEmpty) return null;
    final fresh =
        choices.where((item) => !recent.contains(item.meal.name)).toList();
    final pool = fresh.isEmpty ? choices : fresh;
    return pool[_random.nextInt(pool.length)].meal;
  }

  void shuffleMeal(DateTime date, int index) {
    final current = menu(date);
    final excluded = current.map((meal) => meal.name).toSet();
    final next = _pickMeal(index, excluded, _recentMealNames(date));
    if (next != null) replace(date, index, next);
  }

  void shuffleMenu(DateTime date) {
    // Do not generate a partial menu with invisible, unillustrated meals.
    if (List.generate(3, (slot) => slot).any((slot) =>
        !illustratedCatalog.any((item) => canAssignToMeal(item, slot)))) {
      return;
    }
    final previous = menu(date);
    final recent = _recentMealNames(date);
    final picked = <String>{};
    final next = List<Meal>.generate(3, (slot) {
      final candidate =
          _pickMeal(slot, {...picked, previous[slot].name}, recent) ??
              _pickMeal(slot, picked, recent);
      final meal = candidate ?? previous[slot];
      picked.add(meal.name);
      return meal;
    });
    menus[dateKey(date)] = next;
    notifyListeners();
    repository.saveMenus(menus);
  }

  void toggleFavorite(String name) {
    favorites.contains(name) ? favorites.remove(name) : favorites.add(name);
    notifyListeners();
    repository.saveFavorites(favorites);
  }

  void addIngredients(CatalogItem item) {
    for (final name in item.ingredients) {
      final existing = shoppingQuantities[name];
      if (existing != null) {
        shoppingQuantities[name] = ShoppingQuantity(
            existing.amount, existing.unit,
            hasUnspecified: true);
      }
      shopping.add(name);
    }
    repository.saveShoppingQuantities(shoppingQuantities);
    notifyListeners();
    repository.saveShopping(shopping);
  }

  /// Legacy unquantified entries are preserved and explicitly marked unknown.
  void addRecipe(Recipe recipe, int servings) {
    if (servings < 1 || recipe.baseServings < 1) return;
    for (final ingredient in recipe.ingredients) {
      var name = shopping
              .where((entry) =>
                  entry.toLowerCase() == ingredient.name.toLowerCase())
              .firstOrNull ??
          ingredient.name;
      final amount = ingredient.scaled(recipe.baseServings, servings);
      var previous = shoppingQuantities[name];
      if (amount != null &&
          previous != null &&
          previous.unit != ingredient.unit) {
        // Units with no safe conversion stay in distinct, quantified lines.
        name = '${ingredient.name} (${ingredient.unit})';
        previous = shoppingQuantities[name];
      }
      final existed = shopping.contains(name);
      if (amount != null && amount > 0) {
        if (previous == null) {
          shoppingQuantities[name] = ShoppingQuantity(amount, ingredient.unit,
              hasUnspecified: existed);
        } else if (previous.unit == ingredient.unit) {
          shoppingQuantities[name] = ShoppingQuantity(
              previous.amount + amount, previous.unit,
              hasUnspecified: previous.hasUnspecified);
        }
      } else if (previous != null) {
        shoppingQuantities[name] = ShoppingQuantity(
            previous.amount, previous.unit,
            hasUnspecified: true);
      }
      shopping.add(name);
    }
    repository.saveShopping(shopping);
    repository.saveShoppingQuantities(shoppingQuantities);
    notifyListeners();
  }

  void addManualIngredient(String input) {
    final name = input.trim();
    if (name.isEmpty) return;
    final existingName = shopping
            .where((entry) => entry.toLowerCase() == name.toLowerCase())
            .firstOrNull ??
        name;
    final previous = shoppingQuantities[existingName];
    if (previous != null) {
      shoppingQuantities[existingName] = ShoppingQuantity(
          previous.amount, previous.unit,
          hasUnspecified: true);
      repository.saveShoppingQuantities(shoppingQuantities);
    }
    shopping.add(existingName);
    repository.saveShopping(shopping);
    notifyListeners();
  }

  void removeIngredient(String name) {
    shopping.remove(name);
    checked.remove(name);
    shoppingQuantities.remove(name);
    repository.saveShoppingQuantities(shoppingQuantities);
    notifyListeners();
    repository.saveShopping(shopping);
    repository.saveChecked(checked);
  }

  void toggleChecked(String name) {
    checked.contains(name) ? checked.remove(name) : checked.add(name);
    notifyListeners();
    repository.saveChecked(checked);
  }

  void setDark(bool value) {
    repository.preferences.setBool('dark', value);
    notifyListeners();
  }

  void setReminders(bool value) {
    repository.preferences.setBool('reminders', value);
    notifyListeners();
  }

  void setTime(int h, int m) {
    repository.preferences.setInt('hour', h);
    repository.preferences.setInt('minute', m);
    notifyListeners();
  }
}
