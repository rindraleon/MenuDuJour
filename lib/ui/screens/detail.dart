part of '../pages.dart';

class MealDetail extends StatelessWidget {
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
            Container(
                height: 190,
                decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(22)),
                child: Icon(iconFor(item),
                    size: 76, color: Theme.of(context).colorScheme.primary)),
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
                  'Préparation : ${item.prepMinutes} min · Cuisson : ${item.cookMinutes} min · ${item.servings} personnes (estimations)'),
            if (item.difficulty != 'À confirmer')
              Text('Difficulté : ${item.difficulty}'),
            const SizedBox(height: 14),
            Text('Ingrédients indicatifs',
                style: Theme.of(context).textTheme.titleMedium),
            Text(item.ingredients.join(' · ')),
            const SizedBox(height: 12),
            const Text(
                'Allergènes : à vérifier selon la recette et la préparation. Les compositions et durées sont indicatives.'),
            const SizedBox(height: 20),
            FilledButton.icon(
                onPressed: item.ingredients.isEmpty
                    ? null
                    : () {
                        planner.addIngredients(item);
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
