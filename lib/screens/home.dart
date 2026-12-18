import 'dart:async';

import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../services/daily_recipe_service.dart';
import '../services/favorites_service.dart';
import '../services/notification_service.dart';
import '../widgets/category_card.dart';
import '../widgets/meal_card.dart';
import '../widgets/load_error.dart';
import '../widgets/reminder_sheet.dart';

class HomeScreen extends StatefulWidget {
  final ApiService api;
  final DailyRecipeService daily;
  final FavoritesService favorites;
  final NotificationService notifications;

  const HomeScreen({
    super.key,
    required this.api,
    required this.daily,
    required this.favorites,
    required this.notifications,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<List<Category>> _categories = widget.api.getCategories();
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
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  isScrollControlled: true,
                  builder: (_) => ReminderSheet(notifications),
                ),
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
                if (result.hasError) return const Center(child: Text('Неуспешно вчитување.'));
                if (!result.hasData) return const Center(child: CircularProgressIndicator());
                final categories = result.requireData
                    .where((c) => c.name.toLowerCase().contains(_query))
                    .toList();
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  itemCount: categories.length + (_query.isEmpty ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index < categories.length) return CategoryCard(category: categories[index]);
                    return _DailyCard(daily: widget.daily, favorites: widget.favorites);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyCard extends StatefulWidget {
  final DailyRecipeService daily;
  final FavoritesService favorites;
  const _DailyCard({required this.daily, required this.favorites});

  @override
  State<_DailyCard> createState() => _DailyCardState();
}

class _DailyCardState extends State<_DailyCard> {
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  late Future<Meal> _meal;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    _load();
  }

  void _load() {
    _meal = widget.daily.today();
    _timer?.cancel();
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _timer = Timer(tomorrow.difference(now), _refresh);
  }

  void _refresh() => setState(_load);

  @override
  void dispose() {
    _lifecycle.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    child: SizedBox(
      height: 212,
      child: FutureBuilder(
        future: _meal,
        builder: (context, snapshot) {
          if (snapshot.hasError) return LoadError(_refresh);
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
