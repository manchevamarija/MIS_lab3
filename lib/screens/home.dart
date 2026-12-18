import 'dart:async';

import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal_detail.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';
import '../services/notification_service.dart';
import '../widgets/category_card.dart';
import '../widgets/meal_card.dart';
import '../widgets/load_error.dart';

class HomeScreen extends StatefulWidget {
  final ApiService api;

  final FavoritesService favorites;
  final NotificationService notifications;

  const HomeScreen({
    super.key,
    required this.api,

    required this.favorites,
    required this.notifications,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Category>> _categories = widget.api.getCategories();
  Future<MealDetail>? _daily;
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    _refreshAtMidnight();
  }

  void _refreshAtMidnight() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(tomorrow.difference(now), () {
      setState(() => _daily = null);
      _refreshAtMidnight();
    });
  }

  @override
  void dispose() {
    _midnight?.cancel();
    super.dispose();
  }

  String _query = '';

  @override
  Widget build(BuildContext context) {
    final notifications = widget.notifications;
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.favorite_border),
          tooltip: 'Омилени рецепти',
          onPressed: () => Navigator.pushNamed(context, '/favorites'),
        ),
        title: const FittedBox(fit: BoxFit.scaleDown, child: Text('Категории на јадења')),
        centerTitle: true,
        backgroundColor: const Color(0xFF1B2A41),
        foregroundColor: Colors.white,
        actions: [
          if (notifications.supported)
            ListenableBuilder(
              listenable: notifications,
              builder: (context, _) => IconButton(
                icon: Icon(
                  notifications.enabled ? Icons.notifications_active : Icons.notifications_none,
                ),
                tooltip: 'Дневен потсетник',
                onPressed: !notifications.ready
                    ? null
                    : () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final message = await notifications.toggle();
                        if (mounted) messenger.showSnackBar(SnackBar(content: Text(message)));
                      },
              ),
            ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Случаен рецепт',
            onPressed: () => Navigator.pushNamed(context, '/random'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: TextField(
              onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Пребарај категорија',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),

          Expanded(
            child: FutureBuilder(
              future: _categories,
              builder: (context, result) {
                if (result.hasError) {
                  return LoadError(() => setState(() => _categories = widget.api.getCategories()));
                }
                if (!result.hasData) return const Center(child: CircularProgressIndicator());
                final categories = result.requireData
                    .where((c) => c.name.toLowerCase().contains(_query))
                    .toList();
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  itemCount: categories.length + (_query.isEmpty ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index < categories.length) return CategoryCard(category: categories[index]);
                    return _dailyCard();
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _dailyCard() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    child: SizedBox(
      height: 212,
      child: FutureBuilder(
        future: _daily ??= widget.api.getDailyMeal(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return LoadError(() => setState(() => _daily = null));
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Рецепт на денот',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B2A41),
                  ),
                ),
              ),
              Expanded(
                child: MealCard(meal: snapshot.data!, favorites: widget.favorites, daily: true),
              ),
            ],
          );
        },
      ),
    ),
  );
}
