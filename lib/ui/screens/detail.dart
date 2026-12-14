part of '../pages.dart';

class MealDetail extends StatefulWidget {
  const MealDetail(
      {super.key,
      required this.item,
      required this.planner,
      this.date,
      this.slot});
  final CatalogItem item;
  final Planner planner;
  final DateTime? date;
  final int? slot;
  @override
  State<MealDetail> createState() => _MealDetailState();
}

class _MealDetailState extends State<MealDetail> {
  late int servings = recipesByName[widget.item.meal.name]?.baseServings ?? 2;
  CatalogItem get item => widget.item;
  Planner get planner => widget.planner;
  DateTime? get date => widget.date;
  int? get slot => widget.slot;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: planner,
      builder: (context, _) => Scaffold(
          appBar: AppBar(title: Text(item.category), actions: [
            IconButton(
                tooltip: 'Favori',
                icon: Icon(planner.favorites.contains(item.meal.name)
                    ? Icons.favorite
                    : Icons.favorite_border),
                onPressed: () => planner.toggleFavorite(item.meal.name))
          ]),
          body: ListView(padding: const EdgeInsets.all(20), children: [
            if (imageForMeal(item.meal.name) case final asset?)
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(asset,
                      fit: BoxFit.cover,
                      cacheWidth: 960,
                      semanticLabel: 'Illustration générée : ${item.meal.name}',
                      errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                ),
              ),
            const SizedBox(height: 24),
            Text(item.meal.name,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(item.meal.description),
            const SizedBox(height: 18),
            Wrap(spacing: 8, children: [
              if (item.minutes > 0)
                Chip(label: Text('${item.minutes} min · estimation')),
              for (final tag in item.tags) Chip(label: Text(tag))
            ]),
            if (item.region != null)
              Text('Origine indicative : ${item.region}'),
            if (item.prepMinutes != null)
              Text(
                  'Préparation : ${item.prepMinutes} min · Cuisson : ${item.cookMinutes} min (indicatif)'),
            if (item.difficulty != 'À confirmer')
              Text('Difficulté : ${item.difficulty}'),
            const SizedBox(height: 14),
            if (recipesByName[item.meal.name] case final recipe?) ...[
              Row(children: [
                Expanded(
                    child: Text('Portions : $servings',
                        style: Theme.of(context).textTheme.titleMedium)),
                IconButton(
                    tooltip: 'Moins de portions',
                    onPressed:
                        servings > 1 ? () => setState(() => servings--) : null,
                    icon: const Icon(Icons.remove_circle_outline)),
                IconButton(
                    tooltip: 'Plus de portions',
                    onPressed:
                        servings < 20 ? () => setState(() => servings++) : null,
                    icon: const Icon(Icons.add_circle_outline)),
              ]),
              const Text(
                  'Quantités adaptées proportionnellement ; ajustez les ingrédients au goût.'),
              const SizedBox(height: 10),
              Text('Ingrédients',
                  style: Theme.of(context).textTheme.titleMedium),
              for (final ingredient in recipe.ingredients)
                Text(
                    '• ${ingredient.name} : ${ingredient.amount == null ? 'quantité à votre convenance' : '${formatAmount(ingredient.scaled(recipe.baseServings, servings)!)} ${ingredient.unit}'}'),
              const SizedBox(height: 14),
              Text('Préparation',
                  style: Theme.of(context).textTheme.titleMedium),
              for (var i = 0; i < recipe.steps.length; i++)
                Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('${i + 1}. ${recipe.steps[i]}')),
              const SizedBox(height: 10),
              Text('Recette adaptée pour 4 portions de base. ${recipe.source}',
                  style: Theme.of(context).textTheme.bodySmall),
            ] else ...[
              Text('Ingrédients indicatifs',
                  style: Theme.of(context).textTheme.titleMedium),
              Text(item.ingredients.join(' · ')),
              const Text('Quantités et étapes non renseignées.'),
            ],
            const SizedBox(height: 12),
            const Text(
                'Allergènes : à vérifier selon les ingrédients et la préparation ; attention aux contaminations croisées.'),
            const SizedBox(height: 20),
            FilledButton.icon(
                onPressed: item.ingredients.isEmpty
                    ? null
                    : () {
                        final recipe = recipesByName[item.meal.name];
                        if (recipe == null) {
                          planner.addIngredients(item);
                        } else {
                          planner.addRecipe(recipe, servings);
                        }
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text(
                                'Ingrédients ajoutés à la liste de courses')));
                      },
                icon: const Icon(Icons.add_shopping_cart),
                label: Text(item.ingredients.isEmpty
                    ? 'Ingrédients non renseignés'
                    : 'Ajouter les ingrédients aux courses')),
            if (date != null && slot != null)
              OutlinedButton.icon(
                  onPressed: () {
                    planner.shuffleMeal(date!, slot!);
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.shuffle),
                  label: const Text('Changer ce repas'))
          ])));
}
