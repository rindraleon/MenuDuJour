import 'package:flutter/material.dart';
import 'data/repository.dart';
import 'data/meal_images.dart';
import 'state/planner.dart';
import 'ui/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BootstrapApp());
}

class BootstrapApp extends StatefulWidget {
  const BootstrapApp({super.key});
  @override
  State<BootstrapApp> createState() => _BootstrapAppState();
}

class _BootstrapAppState extends State<BootstrapApp> {
  late Future<LocalRepository> loading = _load();

  Future<LocalRepository> _load() async {
    await validateMealImages();
    return LocalRepository.open();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<LocalRepository>(
        future: loading,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return MenuApp(planner: Planner(snapshot.data!));
          }
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: snapshot.hasError
                    ? Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.error_outline, size: 40),
                        const SizedBox(height: 12),
                        const Text(
                            'Impossible de charger les données locales.'),
                        TextButton(
                          onPressed: () => setState(() {
                            loading = _load();
                          }),
                          child: const Text('Réessayer'),
                        ),
                      ])
                    : const CircularProgressIndicator(
                        semanticsLabel: 'Chargement du menu'),
              ),
            ),
          );
        },
      );
}
