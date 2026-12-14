import '../core/recipe.dart';

/// Recette adaptée d'une source identifiée, quantités pour 4 portions choisies
/// dans la fourchette 4 à 6 de la source. Les accompagnements restent non chiffrés.
const recipesByName = <String, Recipe>{
  'Akoho sy voanio': Recipe(
    baseServings: 4,
    source:
        'Agir avec Madagascar, Poulet au lait de coco : https://agir-avec-madagascar.over-blog.com/poulet-au-lait-de-coco',
    ingredients: [
      RecipeIngredient('Poulet', 1000, 'g'),
      RecipeIngredient('Lait de coco', 400, 'ml'),
      RecipeIngredient('Ail', 4, 'gousse(s)'),
      RecipeIngredient('Gingembre', 2, 'cm'),
      RecipeIngredient('Oignon', 1, 'pièce(s)'),
      RecipeIngredient('Tomates', 2, 'pièce(s)'),
      RecipeIngredient('Curcuma', 1, 'c. à café'),
      RecipeIngredient('Huile de cuisson', null, ''),
      RecipeIngredient('Sel', null, ''),
      RecipeIngredient('Riz', null, ''),
    ],
    steps: [
      'Couper le poulet en morceaux. Émincer l’oignon, l’ail, le gingembre et les tomates.',
      'Faire dorer le poulet dans un peu d’huile, puis faire revenir les aromates. Ajouter les tomates et le curcuma.',
      'Verser le lait de coco et laisser mijoter à couvert environ 30 minutes. Vérifier la cuisson complète du poulet à cœur.',
      'Servir chaud avec du riz cuit. Adapter l’assaisonnement à votre goût.',
    ],
  ),
};
