import 'package:flutter/material.dart';

import '../services/favorites_service.dart';
import '../widgets/meal_grid.dart';

class FavoritesScreen extends StatelessWidget {
  final FavoritesService favorites;

  const FavoritesScreen({super.key, required this.favorites});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.grey.shade100,
    appBar: AppBar(
      title: const Text('Омилени рецепти'),
      centerTitle: true,
      backgroundColor: const Color(0xFF1B2A41),
      foregroundColor: Colors.white,
    ),
    body: ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        final meals = favorites.meals;
        if (meals.isEmpty) return const Center(child: Text('Нема омилени рецепти'));
        return MealGrid(meals: meals, favorites: favorites);
      },
    ),
  );
}
