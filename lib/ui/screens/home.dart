part of '../pages.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.planner, required this.openCatalog});
  final Planner planner;
  final VoidCallback openCatalog;
  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return AnimatedBuilder(
        animation: planner,
        builder: (context, _) => ListView(children: [
              PageHeading('Salama !',
                  caption: '${dateLabel(today)} · Votre table malagasy'),
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Card(
                      color: forest,
                      child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Vos repas du jour',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                const Text(
                                    'Trois idées locales, à votre rythme.',
                                    style: TextStyle(color: Colors.white70)),
                                const SizedBox(height: 12),
                                FilledButton.tonalIcon(
                                    onPressed: () {
                                      planner.shuffleMenu(today);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content: Text(
                                                  'Nouveau menu enregistré')));
                                    },
                                    icon: const Icon(Icons.shuffle),
                                    label: const Text('Changer le menu'))
                              ])))),
              const PageHeading('Aujourd’hui',
                  caption: 'Touchez un plat pour consulter ses détails.'),
              ...List.generate(3, (index) {
                final meal = planner.menu(today)[index];
                final item = itemForMeal(meal, index);
                if (imageForMeal(meal.name) == null) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: UnillustratedSlot(
                      label: mealLabels[index],
                      onChoose: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) => CatalogPage(
                                  planner: planner,
                                  selectedDate: today,
                                  selectedIndex: index))),
                    ),
                  );
                }
                return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: MealTile(
                        item: item,
                        planner: planner,
                        onTap: () => openMeal(context, item, planner,
                            date: today, slot: index),
                        trailing: IconButton(
                            tooltip: 'Choisir un autre plat',
                            icon: const Icon(Icons.swap_horiz),
                            onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                    builder: (_) => CatalogPage(
                                        planner: planner,
                                        selectedDate: today,
                                        selectedIndex: index))))));
              }),
              Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                  child: OutlinedButton.icon(
                      onPressed: openCatalog,
                      icon: const Icon(Icons.search),
                      label: const Text('Explorer tous les plats')))
            ]));
  }
}
