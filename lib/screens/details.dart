import 'package:flutter/material.dart';

import '../models/meal_detail.dart';
import '../services/favorites_service.dart';
import '../widgets/favorite_button.dart';
import '../widgets/load_error.dart';
import '../widgets/recipe_image.dart';

class DetailsScreen extends StatefulWidget {
  final String title;
  final Future<MealDetail> Function() load;
  final FavoritesService favorites;

  const DetailsScreen({
    super.key,
    this.title = 'Рецепт',
    required this.load,
    required this.favorites,
  });

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late Future<MealDetail> _meal = widget.load();

  Widget _section(String title, Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          FutureBuilder(
            future: _meal,
            builder: (context, result) => result.hasData
                ? FavoriteButton(favorites: widget.favorites, meal: result.data!)
                : const SizedBox.shrink(),
          ),
        ],
        centerTitle: true,
        backgroundColor: const Color(0xFF1B2A41),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder(
        future: _meal,
        builder: (context, result) {
          if (result.hasError) return LoadError(() => setState(() => _meal = widget.load()));
          if (!result.hasData) return const Center(child: CircularProgressIndicator());
          final meal = result.requireData;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RecipeImage(meal.image, width: double.infinity, height: 250, fit: BoxFit.cover),
                const SizedBox(height: 16),
                Text(
                  meal.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B2A41),
                  ),
                ),
                const SizedBox(height: 4),
                Text(meal.category, style: TextStyle(color: Colors.grey.shade600)),
                const SizedBox(height: 16),
                _section(
                  'Состојки',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: meal.ingredients
                        .map(
                          (item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Text('• $item'),
                          ),
                        )
                        .toList(),
                  ),
                ),
                _section(
                  'Инструкции',
                  Text(meal.instructions, style: const TextStyle(height: 1.5)),
                ),
                if (meal.youtube.isNotEmpty)
                  _section(
                    'YouTube',
                    SelectableText(meal.youtube, style: const TextStyle(color: Colors.blue)),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
