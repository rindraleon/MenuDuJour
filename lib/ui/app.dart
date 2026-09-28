import 'package:flutter/material.dart';
import '../state/planner.dart';
import 'pages.dart';
import 'design.dart';

class MenuApp extends StatelessWidget {
  const MenuApp({super.key, required this.planner});
  final Planner planner;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: planner,
        builder: (context, child) => MaterialApp(
          title: 'Menu du jour',
          debugShowCheckedModeBanner: false,
          theme: appTheme(Brightness.light),
          darkTheme: appTheme(Brightness.dark),
          themeMode: planner.dark ? ThemeMode.dark : ThemeMode.light,
          home: AppShell(planner: planner),
        ),
      );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.planner});
  final Planner planner;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int page = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
            child: IndexedStack(index: page, children: [
          HomePage(
              planner: widget.planner,
              openCatalog: () => setState(() => page = 1)),
          CatalogPage(planner: widget.planner),
          FavoritesPage(planner: widget.planner),
          PlanPage(planner: widget.planner),
          ProfilePage(planner: widget.planner)
        ])),
        bottomNavigationBar: NavigationBar(
            selectedIndex: page,
            onDestinationSelected: (index) => setState(() => page = index),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Accueil'),
              NavigationDestination(
                  icon: Icon(Icons.restaurant_menu_outlined),
                  label: 'Catalogue'),
              NavigationDestination(
                  icon: Icon(Icons.favorite_border),
                  selectedIcon: Icon(Icons.favorite),
                  label: 'Favoris'),
              NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined), label: 'Planning'),
              NavigationDestination(
                  icon: Icon(Icons.person_outline), label: 'Profil'),
            ]),
      );
}
