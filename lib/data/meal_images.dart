import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// Images generated for specific dishes. Never infer a dietary certification
/// from an image or reuse it for a different dish.
const mealImageAssets = <String, String>{
  'Mofo gasy': 'assets/images/meals/mofo.webp',
  'Akoho sy voanio': 'assets/images/meals/akoho.webp',
  'Romazava sy vary': 'assets/images/meals/romazava.webp',
  'Ravitoto sy henakisoa': 'assets/images/meals/ravitoto.webp',
  'Vary amin’anana': 'assets/images/meals/vary_anana.webp',
  'Koba ravina': 'assets/images/meals/koba_ravina.webp',
  'Mofo akondro': 'assets/images/meals/mofo_akondro.webp',
  'Vary sosoa': 'assets/images/meals/vary_sosoa.webp',
  'Menakely': 'assets/images/meals/menakely.webp',
  'Tsaramaso sy vary': 'assets/images/meals/tsaramaso.webp',
  'Atody sy anana': 'assets/images/meals/atody.webp',
  'Lasopy legioma': 'assets/images/meals/lasopy.webp',
  'Trondro sy lasary': 'assets/images/meals/trondro.webp',
};

/// Only decoded assets are eligible for publication. Starts empty, i.e. fails
/// closed if initialisation cannot be performed.
final Set<String> validatedMealImages = <String>{};

Future<void> validateMealImages({AssetBundle? bundle}) async {
  final assets = bundle ?? rootBundle;
  final valid = <String>{};
  for (final entry in mealImageAssets.entries) {
    try {
      final data = await assets.load(entry.value);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      ));
      final frame = await codec.getNextFrame();
      frame.image.dispose();
      codec.dispose();
      valid.add(entry.key);
    } catch (_) {
      // Missing, corrupt or unsupported: keep the meal data but hide it.
    }
  }
  validatedMealImages
    ..clear()
    ..addAll(valid);
}

String? imageForMeal(String name) =>
    validatedMealImages.contains(name) ? mealImageAssets[name] : null;
