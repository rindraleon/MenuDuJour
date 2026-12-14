import '../core/catalog_item.dart';
import '../core/meal.dart';
import 'catalog.dart';
import 'extra_dishes.dart';
import 'ingredients.dart';
import 'meal_images.dart';

export '../core/catalog_item.dart';

final catalogItems = [
  for (var category = 0; category < malagasyMeals.length; category++)
    for (var i = 0; i < malagasyMeals[category].length; i++)
      CatalogItem(
        meal: malagasyMeals[category][i],
        category: mealLabels[category],
        index: category,
        tags: [
          if (category == 0) 'Petit-déjeuner',
          if (category == 1 || category == 2) 'Plat',
          if (malagasyMeals[category][i].name.contains('Tsaramaso') &&
              !malagasyMeals[category][i].description.contains('viande'))
            'Sans viande indiquée'
        ],
        ingredients: ingredientsByCategory[category][i],
        allergens: const ['À vérifier selon la préparation'],
        // Ne pas inventer de durées à partir de l’index du catalogue.
        minutes: malagasyMeals[category][i].name == 'Akoho sy voanio' ? 60 : 0,
        prepMinutes:
            malagasyMeals[category][i].name == 'Akoho sy voanio' ? 15 : null,
        cookMinutes:
            malagasyMeals[category][i].name == 'Akoho sy voanio' ? 45 : null,
      ),
  for (final seed in extraDishes) _itemFromSeed(seed),
];

CatalogItem _itemFromSeed(DishSeed seed) => CatalogItem(
      meal: Meal(seed.name, seed.description, ''),
      category: seed.category,
      index: -1, // Découverte : pas d'attribution automatique aux trois repas.
      tags: seed.tags,
      ingredients: seed.ingredients,
      allergens: const ['À vérifier selon la préparation'],
      minutes: seed.prepMinutes + seed.cookMinutes,
      prepMinutes: seed.prepMinutes,
      cookMinutes: seed.cookMinutes,
      region: seed.region,
    );

// Les boissons et desserts sont consultables mais ne remplacent pas un repas.
bool canAssignToMeal(CatalogItem item, int slot) {
  if (item.index >= 0) {
    return item.index == slot;
  }
  if (slot == 0) {
    return item.category == 'Petits-déjeuners & goûters' ||
        item.category == 'Street food';
  }
  return const {
    'Riz & céréales',
    'Viandes & volailles',
    'Poissons & fruits de mer',
    'Légumes & accompagnements',
    'Soupes & bouillons',
    'Street food'
  }.contains(item.category);
}

/// Published items have a locally decoded image; source data stays intact.
Iterable<CatalogItem> get illustratedCatalog =>
    catalogItems.where((item) => imageForMeal(item.meal.name) != null);

/// Classification culinaire distincte des créneaux et des régimes.
/// Les propriétés non documentées restent absentes, jamais déduites par défaut.
extension MealClassification on CatalogItem {
  Set<String> get mealTypes => {
        for (var slot = 0; slot < mealLabels.length; slot++)
          if (canAssignToMeal(this, slot)) mealLabels[slot],
        if (category == 'Petits-déjeuners & goûters') 'Collation',
      };

  Set<String> get culinaryCategories => {
        'Malagasy',
        if (category == 'Viandes & volailles' ||
            const {
              'Akoho sy voanio',
              'Romazava sy vary',
              'Ravitoto sy henakisoa'
            }.contains(meal.name))
          'Viande',
        if (category == 'Poissons & fruits de mer' ||
            meal.name == 'Trondro sy lasary')
          'Poisson',
        if (category == 'Légumes & accompagnements' ||
            const {
              'Vary amin’anana',
              'Lasopy legioma',
              'Atody sy anana',
              'Tsaramaso sy vary'
            }.contains(meal.name))
          'Légumes',
        if (category == 'Desserts & douceurs' ||
            const {'Koba ravina', 'Mofo akondro', 'Menakely'}
                .contains(meal.name))
          'Dessert',
        if (category == 'Boissons') 'Boisson',
      };

  // Pas de badge halal, végétarien, végan ou « sans » sans fiche vérifiée.
  Set<String> get verifiedDietaryTags => const {};
}
