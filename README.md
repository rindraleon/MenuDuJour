# Menu du jour

Application **Flutter / Dart uniquement** pour planifier des repas malagasy hors ligne. Le code Flutter est à la racine du dépôt : il n'y a plus de projet React, Vite ou Node.js.

## Démarrer

Flutter **3.47.5** recommandé. Dans la racine de ce dépôt :

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter run
```

Android : SDK Android et JDK 17 requis. Pour un APK de test : `flutter build apk --release`. Sans secrets de signature, ce build utilise une clé **debug**, impropre à la distribution publique. Le workflow de release exige un keystore stocké dans les secrets GitHub Actions.

## Fonctionnalités

- Catalogue hors ligne de **77 fiches malagasy** (25 suggestions de repas et 52 fiches de découverte : plats, collations, desserts et boissons ; sélection non exhaustive), recherche tolérante aux accents, catégories et tags, tri alphabétique ou par durée indicative.
- Menus quotidiens, remplacement d'un plat ou du menu entier, calendrier.
- Favoris et liste de courses par ingrédients indicatifs, avec cases à cocher.
- Réglages locaux (mode sombre et préférence d'heure de rappel) ; les notifications système ne sont **pas** envoyées.
- Recommandations d'hygiène fondées sur les [cinq clés de l'OMS](https://www.who.int/publications/i/item/9789241594639).
- Fonctionnement hors connexion et persistance locale avec `shared_preferences`.

Il s'agit d'un **planificateur**, pas d'un service de livraison : aucun paiement, restaurant ou commande réelle. Les ingrédients, portions, difficultés et durées sont indicatifs ; vérifier les recettes et allergènes avant de cuisiner. Aucune note, avis ou prix n’est inventé.

## Structure

- `lib/core/` : modèles et dates ; `lib/data/` : catalogue typé, filtres, ingrédients, hygiène et stockage ; `lib/state/` : logique métier ; `lib/ui/screens/` : écrans et composants, `lib/ui/app.dart` : navigation et thème.
- `test/` : tests unitaires et widgets.
- `android/`, `ios/`, `web/` : plateformes Flutter générées.
- `.github/workflows/` : contrôles CI, APK en artifact et release signée sur tag `vX.Y.Z`.

Pour signer une release : renseigner les secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`. Ne jamais ajouter keystore ou mot de passe au dépôt. Vérifier l'identifiant Android, les icônes, la politique de confidentialité et la version avant publication.

## Identité visuelle et audit

Nom installé **Menu du jour** sur Android, iOS et Web. Icône originale de l'application dans [`assets/branding/menu_du_jour_icon.png`](assets/branding/menu_du_jour_icon.png), déclinée en icônes adaptatives Android, icônes iOS et icônes Web. Pour les constats, corrections et limites QA, consulter [`QA_AUDIT.md`](QA_AUDIT.md).

## Vérifications

Vérifications actuelles réussies : formatage, `flutter analyze`, 15 tests Flutter et build Web (`flutter build web --release --no-wasm-dry-run -O1`). La compilation APK Android reste à confirmer avec le SDK Android ou dans GitHub Actions ; **aucune APK précompilée n'est incluse**.
