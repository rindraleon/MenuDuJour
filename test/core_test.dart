import 'package:flutter_test/flutter_test.dart';
import 'package:menu_du_jour/core/meal.dart';
import 'package:menu_du_jour/core/shopping_quantity.dart';

void main() {
  group('Meal', () {
    test('round trips through JSON', () {
      const meal = Meal('Riz', 'Riz nature', '30 min');

      expect(Meal.fromJson(meal.toJson()), isA<Meal>());
      expect(Meal.fromJson(meal.toJson()).name, 'Riz');
      expect(Meal.fromJson(meal.toJson()).description, 'Riz nature');
      expect(Meal.fromJson(meal.toJson()).time, '30 min');
    });

    test('formats dates consistently', () {
      expect(dateKey(DateTime(2026, 12, 14)), '2026-12-14');
      expect(dateLabel(DateTime(2026, 12, 14)), 'Lundi 14 décembre');
    });
  });

  group('ShoppingQuantity', () {
    test('round trips amount and unit', () {
      const quantity = ShoppingQuantity(1.5, 'kg');
      final restored = ShoppingQuantity.fromJson(quantity.toJson());

      expect(restored.amount, 1.5);
      expect(restored.unit, 'kg');
      expect(restored.hasUnspecified, isFalse);
    });

    test('preserves an unspecified quantity', () {
      const quantity = ShoppingQuantity(0, '', hasUnspecified: true);
      final restored = ShoppingQuantity.fromJson(quantity.toJson());

      expect(restored.hasUnspecified, isTrue);
    });
  });
}
