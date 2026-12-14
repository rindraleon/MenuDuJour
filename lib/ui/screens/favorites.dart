part of '../pages.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key, required this.planner});
  final Planner planner;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: planner,
      builder: (context, _) {
        final names = <String>{};
        final saved = illustratedCatalog
            .where((item) =>
                planner.favorites.contains(item.meal.name) &&
                names.add(item.meal.name))
            .toList();
        return Column(children: [
          const PageHeading('Favoris',
              caption: 'Vos idées à retrouver facilement'),
          Expanded(
              child: saved.isEmpty
                  ? const EmptyState(
                      icon: Icons.favorite_border,
                      message:
                          'Aucun favori pour le moment.\nExplorez le catalogue pour en ajouter.')
                  : ListView.builder(
                      itemCount: saved.length,
                      itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: MealTile(
                              item: saved[index],
                              planner: planner,
                              onTap: () =>
                                  openMeal(context, saved[index], planner)))))
        ]);
      });
}
