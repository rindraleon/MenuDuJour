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
  Widget build(BuildContext context) {
    final asset = imageForMeal(item.meal.name);
    if (asset == null) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Image.asset(asset,
                fit: BoxFit.cover,
                cacheWidth: 960,
                semanticLabel: 'Illustration générée : ${item.meal.name}',
                errorBuilder: (_, __, ___) => const SizedBox.shrink()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(item.meal.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                        '${item.category}${item.minutes > 0 ? ' · ${item.minutes} min (indicatif)' : ''}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall),
                  ])),
              trailing ??
                  IconButton(
                      tooltip: planner.favorites.contains(item.meal.name)
                          ? 'Retirer des favoris'
                          : 'Ajouter aux favoris',
                      icon: Icon(
                          planner.favorites.contains(item.meal.name)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: colors.primary),
                      onPressed: () => planner.toggleFavorite(item.meal.name)),
            ]),
          ),
        ]),
      ),
    );
  }
}

void openMeal(BuildContext context, CatalogItem item, Planner planner,
        {DateTime? date, int? slot}) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) =>
            MealDetail(item: item, planner: planner, date: date, slot: slot)));

/// Saved meals without an approved image stay in storage, but are not shown.
class UnillustratedSlot extends StatelessWidget {
  const UnillustratedSlot(
      {super.key, required this.label, required this.onChoose});
  final String label;
  final VoidCallback onChoose;
  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          title: Text(label),
          subtitle: const Text(
              'Image indisponible ; le repas enregistré est conservé.'),
          trailing: IconButton(
            tooltip: 'Choisir un plat illustré',
            icon: const Icon(Icons.swap_horiz),
            onPressed: onChoose,
          ),
        ),
      );
}

String shoppingQuantityLabel(ShoppingQuantity? quantity) {
  if (quantity == null) return 'Quantité non renseignée';
  return '${formatAmount(quantity.amount)} ${quantity.unit}${quantity.hasUnspecified ? ' + quantité non renseignée' : ''}';
}
