# Audit QA et UI/UX — Menu du jour

## Constat initial et corrections

| Constat | Correctif |
| --- | --- |
| Nom `menu_du_jour` et icônes Flutter par défaut | Identité originale riz/brèdes créée et déclinée Android (y compris adaptive), iOS, Web ; nom **Menu du jour** sur les trois plateformes. |
| Liste de catalogue insérée dans une colonne à hauteur contrainte | Catalogue en `CustomScrollView` avec `SliverList.builder`, filtres qui se réorganisent sur petit écran. |
| Parcours de favoris : un plat dupliqué matin/soir peut apparaître deux fois | Affichage des favoris dédupliqué par nom. |
| Ancien menu local corrompu ou réglage d'heure invalide | Validation des jours un par un et bornage des heures/minutes ; données valides préservées. |
| Snackbar déclenché après suppression d'une route | `ScaffoldMessenger` conservé avant le retour de navigation. |
| Couleurs codées en dur, faible contraste en mode sombre | Thème Material 3 clair/sombre partagé, couleurs d'icônes dérivées de `ColorScheme`. |
| Aucun geste simple pour sortir d'une recherche vide | Effacement de la recherche et des filtres depuis l'état vide. |
| Détails recettes et valeurs nutritionnelles non vérifiées | Rester honnête : ingrédients et durées estimatifs, pas de nutrition/prix inventés. |

## Vérifications automatisées

- `dart format --output=none --set-exit-if-changed lib test`
- `flutter analyze`
- `flutter test` : recherche, navigation, favori, retour arrière, préservation des filtres, persistance, données invalides, libellés/icônes, tailles 320×568, 844×390 et 1024×768.
- `flutter build web --release --no-wasm-dry-run -O1`.
- `flutter run -d web-server` a servi l'application ; pas de navigateur automatisé Chrome dans cet environnement.

## Limites à valider sur appareil

Android SDK et Chrome ne sont pas présents ici. Compiler l'APK via GitHub Actions ou un poste avec Android SDK, puis contrôler visuellement les appareils physiques (clavier, lecteurs d'écran, contraste, icône sur les différents lanceurs). L'application repose sur des données intégrées hors ligne : elle n'a pas de requêtes réseau à simuler ni d'historique de commandes commerciales. Les préférences de rappel **n'envoient pas** de notifications système.
