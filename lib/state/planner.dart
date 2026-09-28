import 'dart:math';
import 'package:flutter/foundation.dart';
import '../core/meal.dart';
import '../data/catalog.dart';
import '../data/repository.dart';
import '../data/products.dart';

class Planner extends ChangeNotifier {
  Planner(this.repository)
      : menus = repository.readMenus(),
        favorites = repository.readFavorites(),
        shopping = repository.readShopping(),
        checked = repository.readChecked();
  final LocalRepository repository;
  final Random _random = Random();
  final Map<String, List<Meal>> menus;
  final Set<String> favorites;
  final Set<String> shopping;
  final Set<String> checked;
  bool get dark => repository.preferences.getBool('dark') ?? false;
  bool get reminders => repository.preferences.getBool('reminders') ?? false;
  int get hour => (repository.preferences.getInt('hour') ?? 17).clamp(0, 23);
  int get minute =>
      (repository.preferences.getInt('minute') ?? 30).clamp(0, 59);
  List<Meal> menu(DateTime date) =>
      menus[dateKey(date)] ??
      List.generate(
          3,
          (i) => malagasyMeals[i]
              [(date.day + date.month + i) % malagasyMeals[i].length]);
  void replace(DateTime date, int index, Meal meal) {
    final next = List<Meal>.of(menu(date));
    next[index] = meal;
    menus[dateKey(date)] = next;
    notifyListeners();
    repository.saveMenus(menus);
  }

  void shuffleMeal(DateTime date, int index) {
    final choices = catalogItems
        .where((item) =>
            canAssignToMeal(item, index) &&
            item.meal.name != menu(date)[index].name)
        .toList();
    if (choices.isNotEmpty) {
      replace(date, index, choices[_random.nextInt(choices.length)].meal);
    }
  }

  void shuffleMenu(DateTime date) {
    final previous = menu(date);
    final next = List<Meal>.generate(3, (slot) {
      final choices = catalogItems
          .where((item) =>
              canAssignToMeal(item, slot) &&
              item.meal.name != previous[slot].name)
          .toList();
      return choices[_random.nextInt(choices.length)].meal;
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
    shopping.addAll(item.ingredients);
    notifyListeners();
    repository.saveShopping(shopping);
  }

  void removeIngredient(String name) {
    shopping.remove(name);
    checked.remove(name);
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
