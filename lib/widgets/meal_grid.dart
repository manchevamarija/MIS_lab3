import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';
import 'meal_card.dart';

class MealGrid extends StatelessWidget {
  final List<Meal> meals;
  final FavoritesService favorites;

  const MealGrid({super.key, required this.meals, required this.favorites});

  @override
  Widget build(BuildContext context) => GridView.builder(
    padding: const EdgeInsets.all(12),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 0.8,
    ),
    itemCount: meals.length,
    itemBuilder: (context, index) {
      return MealCard(key: ValueKey(meals[index].id), meal: meals[index], favorites: favorites);
    },
  );
}
