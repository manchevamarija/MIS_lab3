import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/details.dart';
import 'screens/home.dart';
import 'screens/favorites.dart';
import 'screens/meals.dart';
import 'services/api_service.dart';
import 'services/favorites_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(MyApp(favorites: FavoritesService(prefs)));
}

class MyApp extends StatefulWidget {
  final FavoritesService favorites;
  const MyApp({super.key, required this.favorites});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final navigator = GlobalKey<NavigatorState>();
  final api = ApiService();
  final notifications = NotificationService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await notifications.initialize(() {
          navigator.currentState?.pushNamedAndRemoveUntil('/daily', (route) => route.isFirst);
        });
      } catch (error) {
        debugPrint('Notification setup failed: $error');
      }
    });
  }

  @override
  void dispose() {
    notifications.dispose();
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
        '/': (_) => HomeScreen(api: api, favorites: widget.favorites, notifications: notifications),
        '/meals': (context) => MealsScreen(
          api: api,
          favorites: widget.favorites,
          category: ModalRoute.of(context)!.settings.arguments as String,
        ),
        '/details': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as String;
          return DetailsScreen(load: () => api.getMealDetail(id), favorites: widget.favorites);
        },
        '/daily': (_) => DetailsScreen(
          load: api.getDailyMeal,
          favorites: widget.favorites,
          title: 'Рецепт на денот',
        ),
        '/random': (_) => DetailsScreen(load: api.getRandomMeal, favorites: widget.favorites),
      },
    );
  }
}
