import 'products.dart';

String _fold(String value) {
  const accents = {
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'à': 'a',
    'â': 'a',
    'î': 'i',
    'ï': 'i',
    'ô': 'o',
    'ù': 'u',
    'û': 'u',
    'ç': 'c',
    'œ': 'oe',
    '’': "'"
  };
  var result = value.toLowerCase().trim();
  accents.forEach((from, to) => result = result.replaceAll(from, to));
  return result.replaceAll(RegExp(r"[^a-z0-9]+"), " ").trim();
}

class CatalogQuery {
  const CatalogQuery(
      {this.text = '',
      this.category = 'Tout',
      this.tag = 'Tous',
      this.sort = 'Nom',
      this.mealIndex});
  final String text;
  final String category;
  final String tag;
  final String sort;
  final int? mealIndex;

  List<CatalogItem> apply(Iterable<CatalogItem> source) {
    final needle = _fold(text);
    final results = source
        .where((item) =>
            (mealIndex == null || canAssignToMeal(item, mealIndex!)) &&
            (category == 'Tout' || item.category == category) &&
            (tag == 'Tous' || item.tags.contains(tag)) &&
            _fold('${item.meal.name} ${item.meal.description} ${item.category} ${item.tags.join(' ')} ${item.region ?? ''}')
                .contains(needle))
        .toList();
    switch (sort) {
      case 'Rapides':
        results.sort((a, b) => a.minutes.compareTo(b.minutes));
      case 'Nom':
        results.sort((a, b) => a.meal.name.compareTo(b.meal.name));
    }
    return results;
  }
}
