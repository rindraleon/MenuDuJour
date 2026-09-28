part of '../pages.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage(
      {super.key,
      required this.planner,
      this.selectedDate,
      this.selectedIndex});
  final Planner planner;
  final DateTime? selectedDate;
  final int? selectedIndex;
  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final searchController = TextEditingController();
  String query = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void clearFilters() {
    searchController.clear();
    setState(() {
      query = '';
      category = 'Tout';
      tag = 'Tous';
      sort = 'Nom';
    });
  }

  String category = 'Tout';
  String sort = 'Nom';
  String tag = 'Tous';

  @override
  Widget build(BuildContext context) {
    final items = CatalogQuery(
            text: query,
            category: category,
            tag: tag,
            sort: sort,
            mealIndex: widget.selectedIndex)
        .apply(catalogItems);
    final categories = [
      'Tout',
      ...catalogItems.map((item) => item.category).toSet()
    ];
    final tags = ['Tous', ...catalogItems.expand((item) => item.tags).toSet()];
    final scroll = CustomScrollView(slivers: [
      SliverToBoxAdapter(
          child: PageHeading(
              widget.selectedDate == null ? 'Catalogue' : 'Choisir un plat',
              caption: widget.selectedDate == null
                  ? '${catalogItems.length} inspirations malagasy à découvrir'
                  : mealLabels[widget.selectedIndex!])),
      SliverToBoxAdapter(
          child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: TextField(
          controller: searchController,
          textInputAction: TextInputAction.search,
          onChanged: (value) => setState(() => query = value),
          decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Nom, ingrédient ou région',
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Effacer la recherche',
                      onPressed: () {
                        searchController.clear();
                        setState(() => query = '');
                      },
                      icon: const Icon(Icons.close)),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
        ),
      )),
      SliverToBoxAdapter(
          child: SizedBox(
              height: 55,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final entry in categories)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                          label: Text(entry),
                          selected: category == entry,
                          onSelected: (_) => setState(() => category = entry)),
                    )
                ],
              ))),
      SliverToBoxAdapter(
          child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: LayoutBuilder(builder: (context, constraints) {
          final tagDropdown = DropdownButton<String>(
              value: tag,
              isExpanded: true,
              items: [
                for (final value in tags)
                  DropdownMenuItem(value: value, child: Text(value))
              ],
              onChanged: (value) => setState(() => tag = value!));
          final sortDropdown = DropdownButton<String>(
              value: sort,
              isExpanded: true,
              items: [
                for (final value in ['Nom', 'Rapides'])
                  DropdownMenuItem(value: value, child: Text(value))
              ],
              onChanged: (value) => setState(() => sort = value!));
          return constraints.maxWidth < 340
              ? Column(children: [tagDropdown, sortDropdown])
              : Row(children: [
                  Expanded(flex: 3, child: tagDropdown),
                  const SizedBox(width: 12),
                  Expanded(flex: 2, child: sortDropdown)
                ]);
        }),
      )),
      if (items.isEmpty)
        SliverToBoxAdapter(
            child: SizedBox(
                height: 195,
                child: EmptyState(
                    icon: Icons.search_off,
                    message: 'Aucun plat trouvé. Essayez un autre filtre.',
                    action: OutlinedButton(
                        onPressed: clearFilters,
                        child: const Text('Effacer les filtres')))))
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          sliver: SliverList.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return MealTile(
                    key: ValueKey('${item.category}-${item.meal.name}'),
                    item: item,
                    planner: widget.planner,
                    onTap: () {
                      if (widget.selectedDate != null &&
                          widget.selectedIndex != null) {
                        widget.planner.replace(widget.selectedDate!,
                            widget.selectedIndex!, item.meal);
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Repas ajouté au planning')));
                      } else {
                        openMeal(context, item, widget.planner);
                      }
                    });
              }),
        ),
    ]);
    return widget.selectedDate == null
        ? scroll
        : Scaffold(
            appBar: AppBar(title: Text(mealLabels[widget.selectedIndex!])),
            body: SafeArea(child: scroll),
          );
  }
}
