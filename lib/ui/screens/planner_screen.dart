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
                    initialDate: selected,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    onDateChanged: (date) => setState(() => selected = date))),
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(dateLabel(selected),
                    style: Theme.of(context).textTheme.titleLarge)),
            ...List.generate(3, (index) {
              final meal = widget.planner.menu(selected)[index];
              final item = itemForMeal(meal, index);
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
                  secondary: IconButton(
                      tooltip: 'Retirer des courses',
                      icon: const Icon(Icons.close),
                      onPressed: () => widget.planner.removeIngredient(name))),
            const SizedBox(height: 30)
          ]));
}
