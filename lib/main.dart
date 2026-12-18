import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/details.dart';
import 'screens/home.dart';
import 'screens/favorites.dart';
import 'screens/meals.dart';
import 'services/api_service.dart';
import 'services/daily_recipe_service.dart';
import 'services/favorites_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final api = ApiService();
  runApp(
    MyApp(
      api: api,
      favorites: FavoritesService(prefs),
      daily: DailyRecipeService(api, prefs),
      notifications: NotificationService(),
    ),
  );
}

class MyApp extends StatefulWidget {
  final ApiService api;
  final FavoritesService favorites;
  final DailyRecipeService daily;
  final NotificationService notifications;

  const MyApp({
    super.key,
    required this.api,
    required this.favorites,
    required this.daily,
    required this.notifications,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await widget.notifications.initialize(() {
          navigator.currentState?.pushNamedAndRemoveUntil('/daily', (route) => route.isFirst);
        });
      } catch (error) {
        debugPrint('Notification setup failed: $error');
      }
    });
  }

  @override
  void dispose() {
    widget.notifications.dispose();
    widget.favorites.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Рецепти',
      navigatorKey: navigator,
      routes: {
        '/favorites': (_) => FavoritesScreen(favorites: widget.favorites),
        '/': (_) => HomeScreen(
          api: widget.api,
          favorites: widget.favorites,
          daily: widget.daily,
          notifications: widget.notifications,
        ),
        '/meals': (context) => MealsScreen(
          api: widget.api,
          favorites: widget.favorites,
          category: ModalRoute.of(context)!.settings.arguments as String,
        ),
        '/details': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as String;
          return DetailsScreen(
            load: () => widget.api.getMealDetail(id),
            favorites: widget.favorites,
          );
        },
        '/daily': (_) => DetailsScreen(
          load: widget.daily.today,
          favorites: widget.favorites,
          title: 'Рецепт на денот',
        ),
        '/random': (_) =>
            DetailsScreen(load: widget.api.getRandomMeal, favorites: widget.favorites),
      },
    );
  }
}
