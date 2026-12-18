import 'meal.dart';

class MealDetail extends Meal {
  final String category;
  final String instructions;
  final List<String> ingredients;
  final String youtube;

  const MealDetail({
    required super.id,
    required super.name,
    required super.image,
    required this.category,
    required this.instructions,
    required this.ingredients,
    required this.youtube,
  });

  factory MealDetail.fromJson(Map<String, dynamic> data) {
    final ingredients = <String>[];
    for (var i = 1; i <= 20; i++) {
      final ingredient = (data['strIngredient$i'] ?? '').toString().trim();
      final measure = (data['strMeasure$i'] ?? '').toString().trim();
      if (ingredient.isNotEmpty) {
        ingredients.add(measure.isEmpty ? ingredient : '$ingredient - $measure');
      }
    }
    return MealDetail(
      id: data['idMeal'],
      name: data['strMeal'],
      image: data['strMealThumb'],
      category: data['strCategory'] ?? '',
      instructions: data['strInstructions'] ?? '',
      ingredients: ingredients,
      youtube: data['strYoutube'] ?? '',
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'strCategory': category,
    'strInstructions': instructions,
    'strYoutube': youtube,
    for (var i = 0; i < ingredients.length; i++) 'strIngredient${i + 1}': ingredients[i],
  };
}
