part of '../pages.dart';

IconData iconFor(CatalogItem item) {
  if (item.category == 'Boissons') return Icons.local_drink_outlined;
  if (item.category == 'Desserts & douceurs') return Icons.cake_outlined;
  if (item.category == 'Street food') return Icons.tapas_outlined;
  if (item.category == 'Poissons & fruits de mer') {
    return Icons.set_meal_outlined;
  }
  if (item.category == 'Légumes & accompagnements') return Icons.eco_outlined;
  if (item.index == 0) return Icons.breakfast_dining;
  if (item.index == 2) return Icons.dinner_dining;
  return Icons.rice_bowl;
}

CatalogItem itemForMeal(Meal meal, int index) {
  for (final item in catalogItems) {
    if (item.meal.name == meal.name && canAssignToMeal(item, index)) {
      return item;
    }
  }
  // Conserve fidèlement les menus persistés avant la migration du catalogue.
  return CatalogItem(
    meal: meal,
    category: mealLabels[index],
    index: index,
    tags: const [],
    ingredients: const [],
    allergens: const ['À vérifier selon la préparation'],
    minutes: 0,
  );
}

class PageHeading extends StatelessWidget {
  const PageHeading(this.title, {super.key, this.caption});
  final String title;
  final String? caption;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        if (caption != null)
          Padding(
              padding: const EdgeInsets.only(top: 5),
              child:
                  Text(caption!, style: Theme.of(context).textTheme.bodyMedium))
      ]));
}

class EmptyState extends StatelessWidget {
  const EmptyState(
      {super.key, required this.icon, required this.message, this.action});
  final IconData icon;
  final String message;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(
      child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 52, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (action != null)
              Padding(padding: const EdgeInsets.only(top: 12), child: action!)
          ])));
}

class MealTile extends StatelessWidget {
  const MealTile(
      {super.key,
      required this.item,
      required this.planner,
      this.onTap,
      this.trailing});
  final CatalogItem item;
  final Planner planner;
  final VoidCallback? onTap;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Card(
      child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(iconFor(item),
                  color: Theme.of(context).colorScheme.primary)),
          title: Text(item.meal.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(
              '${item.category}${item.minutes > 0 ? ' · ${item.minutes} min (indicatif)' : ''}\n${item.meal.description}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          isThreeLine: true,
          onTap: onTap,
          trailing: trailing ??
              IconButton(
                  tooltip: planner.favorites.contains(item.meal.name)
                      ? 'Retirer des favoris'
                      : 'Ajouter aux favoris',
                  icon: Icon(
                      planner.favorites.contains(item.meal.name)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: Theme.of(context).colorScheme.primary),
                  onPressed: () => planner.toggleFavorite(item.meal.name))));
}

void openMeal(BuildContext context, CatalogItem item, Planner planner,
        {DateTime? date, int? slot}) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) =>
            MealDetail(item: item, planner: planner, date: date, slot: slot)));
