import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';
import '../widgets/meal_grid.dart';
import '../widgets/load_error.dart';

class MealsScreen extends StatefulWidget {
  final ApiService api;
  final FavoritesService favorites;
  final String category;

  const MealsScreen({
    super.key,
    required this.api,
    required this.favorites,
    required this.category,
  });

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  late Future<List<Meal>> _meals = widget.api.getMealsByCategory(widget.category);
  String _query = '';

  void _searchMeals(String query) {
    setState(() {
      _query = query.trim();
      _meals = _query.isEmpty
          ? widget.api.getMealsByCategory(widget.category)
          : widget.api.searchMeals(_query, widget.category);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(widget.category),
        centerTitle: true,
        backgroundColor: const Color(0xFF1B2A41),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            tooltip: 'Омилени рецепти',
            onPressed: () => Navigator.pushNamed(context, '/favorites'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 6),
            child: TextField(
              onSubmitted: _searchMeals,
              decoration: InputDecoration(
                hintText: 'Пребарај јадење',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder(
              future: _meals,
              builder: (context, result) {
                if (result.hasError) return LoadError(() => _searchMeals(_query));
                if (result.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final meals = result.requireData;
                if (meals.isEmpty) return const Center(child: Text('Нема пронајдени јадења'));
                return MealGrid(meals: meals, favorites: widget.favorites);
              },
            ),
          ),
        ],
      ),
    );
  }
}
