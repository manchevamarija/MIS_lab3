import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';
import 'favorite_button.dart';
import 'recipe_image.dart';

class MealCard extends StatelessWidget {
  final Meal meal;

  final FavoritesService favorites;
  final bool daily;
  const MealCard({super.key, required this.meal, required this.favorites, this.daily = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, daily ? '/daily' : '/details', arguments: meal.id);
      },
      child: Card(
        color: Colors.white,
        margin: EdgeInsets.zero,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RecipeImage(meal.image),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: FavoriteButton(favorites: favorites, meal: meal),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
              child: Text(
                meal.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1B2A41)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
