part of '../pages.dart';

class PlanPage extends StatefulWidget {
  const PlanPage({super.key, required this.planner});
  final Planner planner;
  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  DateTime selected = DateTime.now();
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.planner,
      builder: (context, _) => ListView(children: [
            const PageHeading('Planning',
                caption: 'Organisez vos repas au quotidien'),
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: CalendarDatePicker(
                    key: ValueKey(dateKey(selected)),
                    initialDate: selected,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    onDateChanged: (date) => setState(() => selected = date))),
            SizedBox(
              height: 56,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 7,
                itemBuilder: (context, index) {
                  final monday =
                      selected.subtract(Duration(days: selected.weekday - 1));
                  final day = monday.add(Duration(days: index));
                  return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                          label: Text(
                              '${weekdays[index].substring(0, 3)} ${day.day}'),
                          selected: dateKey(day) == dateKey(selected),
                          onSelected: (_) => setState(() => selected = day)));
                },
              ),
            ),
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(dateLabel(selected),
                    style: Theme.of(context).textTheme.titleLarge)),
            ...List.generate(3, (index) {
              final meal = widget.planner.menu(selected)[index];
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
                                planner: widget.planner,
                                selectedDate: selected,
                                selectedIndex: index))),
                  ),
                );
              }
              return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: MealTile(
                      item: item,
                      planner: widget.planner,
                      onTap: () => openMeal(context, item, widget.planner,
                          date: selected, slot: index),
                      trailing: IconButton(
                          tooltip: 'Modifier le repas',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                  builder: (_) => CatalogPage(
                                      planner: widget.planner,
                                      selectedDate: selected,
                                      selectedIndex: index))))));
            }),
            Padding(
                padding: const EdgeInsets.all(20),
                child: FilledButton.icon(
                    onPressed: () => widget.planner.shuffleMenu(selected),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Proposer un autre menu'))),
            const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('LISTE DE COURSES',
                    style: TextStyle(fontWeight: FontWeight.bold))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                      onPressed: () async {
                        final controller = TextEditingController();
                        final result = await showDialog<String>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                                  title: const Text('Ajouter un produit'),
                                  content: TextField(
                                      controller: controller,
                                      autofocus: true,
                                      decoration: const InputDecoration(
                                          labelText: 'Nom du produit')),
                                  actions: [
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogContext),
                                        child: const Text('Annuler')),
                                    FilledButton(
                                        onPressed: () => Navigator.pop(
                                            dialogContext, controller.text),
                                        child: const Text('Ajouter'))
                                  ],
                                ));
                        if (result != null) {
                          widget.planner.addManualIngredient(result);
                        }
                        controller.dispose();
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Ajouter un produit'))),
            ),
            if (widget.planner.shopping.isEmpty)
              const SizedBox(
                  height: 95,
                  child: EmptyState(
                      icon: Icons.shopping_basket_outlined,
                      message: 'Liste vide. Ajoutez un plat depuis sa fiche.')),
            for (final name in widget.planner.shopping.toList()..sort())
              CheckboxListTile(
                  value: widget.planner.checked.contains(name),
                  onChanged: (_) => widget.planner.toggleChecked(name),
                  title: Text(name),
                  subtitle: Text(shoppingQuantityLabel(
                      widget.planner.shoppingQuantities[name])),
                  secondary: IconButton(
                      tooltip: 'Retirer des courses',
                      icon: const Icon(Icons.close),
                      onPressed: () => widget.planner.removeIngredient(name))),
            const SizedBox(height: 30)
          ]));
}
