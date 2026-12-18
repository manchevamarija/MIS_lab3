import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';

class FavoriteButton extends StatelessWidget {
  final FavoritesService favorites;
  final Meal meal;

  const FavoriteButton({super.key, required this.favorites, required this.meal});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: favorites,
    builder: (context, _) {
      final saved = favorites.contains(meal.id);
      return IconButton(
        tooltip: saved ? 'Зачуван во омилени' : 'Омилен рецепт',
        style: IconButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: saved ? const Color(0xFFD63150) : const Color(0xFF1B2A41),
        ),
        icon: Icon(saved ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 22),
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          try {
            await favorites.toggle(meal);
          } catch (_) {
            if (messenger.mounted) {
              messenger.showSnackBar(
                const SnackBar(content: Text('Промената не е зачувана на уредот.')),
              );
            }
          }
        },
      );
    },
  );
}
