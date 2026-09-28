import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:menu_du_jour/core/meal.dart';
import 'package:menu_du_jour/data/catalog.dart';
import 'package:menu_du_jour/data/repository.dart';
import 'package:menu_du_jour/data/products.dart';
import 'package:menu_du_jour/state/planner.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('Le catalogue fournit 3 catégories avec plusieurs choix', () {
    expect(malagasyMeals.length, 3);
    expect(malagasyMeals.every((items) => items.length >= 8), isTrue);
  });
  test('Repas, favoris et liste de courses persistent', () async {
    final repository = await LocalRepository.open();
    final planner = Planner(repository);
    final date = DateTime(2026, 9, 28);
    planner.replace(date, 1, malagasyMeals[1][2]);
    planner.toggleFavorite(malagasyMeals[1][2].name);
    planner.addIngredients(catalogItems.firstWhere(
        (e) => e.meal.name == malagasyMeals[1][2].name && e.index == 1));
    planner.toggleChecked('Poulet');
    await Future<void>.delayed(const Duration(milliseconds: 40));
    final restored = Planner(repository);
    expect(restored.menu(date)[1].name, malagasyMeals[1][2].name);
    expect(restored.favorites, contains(malagasyMeals[1][2].name));
    expect(restored.shopping, contains('Poulet'));
    expect(restored.checked, contains('Poulet'));
    expect(dateKey(date), '2026-09-28');
  });
  test('Liste de courses sans doublons et progression persistante', () async {
    final repository = await LocalRepository.open();
    final planner = Planner(repository);
    final item = catalogItems.firstWhere(
        (entry) => entry.meal.name == 'Akoho sy voanio' && entry.index == 1);
    planner.addIngredients(item);
    planner.addIngredients(item);
    expect(planner.shopping.length, item.ingredients.length);
    planner.toggleChecked('Poulet');
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(Planner(repository).checked, contains('Poulet'));
    planner.removeIngredient('Poulet');
    await Future<void>.delayed(const Duration(milliseconds: 40));
    final restored = Planner(repository);
    expect(restored.shopping, isNot(contains('Poulet')));
    expect(restored.checked, isNot(contains('Poulet')));
  });
  test('Une spécialité ajoutée au planning reste affichable après reprise',
      () async {
    final repository = await LocalRepository.open();
    final planner = Planner(repository);
    final date = DateTime(2026, 10, 4);
    final fish = catalogItems
        .firstWhere((item) => item.meal.name == 'Trondro sy voanio');
    planner.replace(date, 1, fish.meal);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(Planner(repository).menu(date)[1].name, 'Trondro sy voanio');
  });
  test('Un menu local corrompu est ignoré sans perdre les autres dates',
      () async {
    final day = DateTime(2026, 9, 28);
    final valid = [
      for (final meal in malagasyMeals.first.take(3)) meal.toJson()
    ];
    SharedPreferences.setMockInitialValues({
      'menus_v1':
          '{"2026-09-28":${jsonEncode(valid)},"2026-09-29":[{"name":"cassé"}]}',
      'hour': 99,
      'minute': -10,
    });
    final planner = Planner(await LocalRepository.open());
    expect(planner.menu(day).length, 3);
    expect(planner.menu(DateTime(2026, 9, 29)).length, 3);
    expect(planner.hour, 23);
    expect(planner.minute, 0);
  });
}
