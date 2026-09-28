import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:menu_du_jour/data/repository.dart';
import 'package:menu_du_jour/state/planner.dart';
import 'package:menu_du_jour/ui/app.dart';
import 'package:menu_du_jour/ui/pages.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('Accueil et navigation catalogue', (tester) async {
    final planner = Planner(await LocalRepository.open());
    await tester.pumpWidget(MenuApp(planner: planner));
    expect(find.text('Salama !'), findsOneWidget);
    await tester.tap(find.text('Catalogue').first);
    await tester.pumpAndSettle();
    expect(find.text('77 inspirations malagasy à découvrir'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'Romazava');
    await tester.pump();
    expect(find.text('Romazava sy vary'), findsWidgets);
  });
  testWidgets('Recherche, détail, favori, retour et filtres conservés',
      (tester) async {
    final planner = Planner(await LocalRepository.open());
    await tester.pumpWidget(MenuApp(planner: planner));
    await tester.tap(find.text('Catalogue').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Godrogodro');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MealTile, 'Godrogodro'));
    await tester.pumpAndSettle();
    expect(find.byType(MealDetail), findsOneWidget);
    await tester.tap(find.byTooltip('Favori'));
    await tester.pump();
    expect(planner.favorites, contains('Godrogodro'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MealTile, 'Godrogodro'), findsOneWidget);
    await tester.tap(find.text('Favoris').first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MealTile, 'Godrogodro'), findsOneWidget);
    await tester.tap(find.text('Catalogue').first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MealTile, 'Godrogodro'), findsOneWidget);
  });

  for (final size in [
    const Size(320, 568),
    const Size(844, 390),
    const Size(1024, 768)
  ]) {
    testWidgets('Navigation sans débordement à ${size.width}×${size.height}',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester
          .pumpWidget(MenuApp(planner: Planner(await LocalRepository.open())));
      for (final name in [
        'Catalogue',
        'Favoris',
        'Planning',
        'Profil',
        'Accueil'
      ]) {
        await tester.tap(find.text(name).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Écran $name sur $size');
      }
    });
  }
}
