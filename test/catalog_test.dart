import 'package:flutter_test/flutter_test.dart';
import 'package:menu_du_jour/data/catalog_query.dart';
import 'package:menu_du_jour/data/products.dart';

void main() {
  test('Catalogue riche et chaque fiche est exploitable', () {
    expect(catalogItems.length, greaterThanOrEqualTo(75));
    final categories = catalogItems.map((item) => item.category).toSet();
    for (final name in [
      'Boissons',
      'Desserts & douceurs',
      'Street food',
      'Poissons & fruits de mer',
      'Viandes & volailles',
      'Légumes & accompagnements'
    ]) {
      expect(categories, contains(name));
    }
    for (final item in catalogItems) {
      expect(item.meal.name.trim(), isNotEmpty);
      expect(item.ingredients, isNotEmpty);
      expect(item.minutes, greaterThan(0));
      expect(item.tags, isNotEmpty);
    }
  });
  test('Recherche sans accent, catégorie et tri', () {
    final drinks =
        const CatalogQuery(text: 'ranon ampango', category: 'Boissons')
            .apply(catalogItems);
    // Le nom possède une apostrophe typographique : recherche tolérante.
    expect(drinks.map((item) => item.meal.name), contains('Ranon’ampango'));
    final desserts =
        const CatalogQuery(category: 'Desserts & douceurs', sort: 'Rapides')
            .apply(catalogItems);
    expect(desserts, isNotEmpty);
    expect(desserts.every((item) => item.category == 'Desserts & douceurs'),
        isTrue);
    expect(desserts.first.minutes, lessThanOrEqualTo(desserts.last.minutes));
    expect(
        const CatalogQuery(text: 'râvitôto').apply(catalogItems), isNotEmpty);
    expect(const CatalogQuery(text: 'plat inexistant').apply(catalogItems),
        isEmpty);
  });
  test('Découvertes intégrables au planning selon le repas', () {
    final mokary =
        catalogItems.firstWhere((item) => item.meal.name == 'Mokary');
    final drink =
        catalogItems.firstWhere((item) => item.meal.name == 'Ranon’ampango');
    final fish = catalogItems
        .firstWhere((item) => item.meal.name == 'Trondro sy voanio');
    expect(canAssignToMeal(mokary, 0), isTrue);
    expect(canAssignToMeal(fish, 1), isTrue);
    expect(canAssignToMeal(fish, 2), isTrue);
    expect(canAssignToMeal(drink, 0), isFalse);
    expect(
        const CatalogQuery(mealIndex: 1)
            .apply(catalogItems)
            .map((item) => item.meal.name),
        contains('Trondro sy voanio'));
    expect(
        const CatalogQuery(mealIndex: 1)
            .apply(catalogItems)
            .map((item) => item.meal.name),
        isNot(contains('Ranon’ampango')));
  });
}
