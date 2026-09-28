class Meal {
  const Meal(this.name, this.description, this.time);
  final String name;
  final String description;
  final String time;

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'time': time,
      };
  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
        json['name'] as String? ?? '',
        json['description'] as String? ?? '',
        json['time'] as String? ?? '',
      );
}

const mealLabels = ['Petit-déjeuner', 'Déjeuner', 'Dîner'];
const weekdays = [
  'Lundi',
  'Mardi',
  'Mercredi',
  'Jeudi',
  'Vendredi',
  'Samedi',
  'Dimanche'
];
const months = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre'
];
String dateKey(DateTime day) =>
    '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
String dateLabel(DateTime day) =>
    '${weekdays[day.weekday - 1]} ${day.day} ${months[day.month - 1]}';
