import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meal_recipes/models/meal.dart';
import 'package:meal_recipes/services/api_service.dart';
import 'package:meal_recipes/services/daily_recipe_service.dart';
import 'package:meal_recipes/services/favorites_service.dart';
import 'package:meal_recipes/services/notification_service.dart';
import 'package:meal_recipes/models/meal_detail.dart';

import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final sample = jsonDecode(File('assets/samples.json').readAsStringSync());
  final offlineMeals = (sample['meals'] as List).map((item) => MealDetail.fromJson(item)).toList();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Favorites survive restart and match by meal id', () async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = FavoritesService(prefs);
    final meal = offlineMeals.first;
    await favorites.toggle(meal);
    await favorites.toggle(offlineMeals.last);
    final restored = FavoritesService(prefs);
    expect(restored.meals.map((item) => item.id), [offlineMeals.last.id, meal.id]);
    await restored.toggle(Meal(id: meal.id, name: 'Other name', image: ''));
    expect(FavoritesService(prefs).contains(meal.id), isFalse);
    expect(restored.meals.single.id, offlineMeals.last.id);
  });

  test(
    'The daily recipe is shared across launch, tap and restart, and resets at midnight',
    () async {
      var count = 0;
      var now = DateTime(2026, 12, 31, 23, 59);
      final prefs = await SharedPreferences.getInstance();
      final api = ApiService(
        client: MockClient((request) async {
          expect(request.url.path, endsWith('/random.php'));
          final meal = offlineMeals[count++];
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'meals': [meal],
              }),
            ),
            200,
          );
        }),
      );
      final daily = DailyRecipeService(api, prefs, now: () => now);
      final meals = await Future.wait([daily.today(), daily.today()]);
      expect(meals.first.id, meals.last.id);
      final restored = await DailyRecipeService(api, prefs, now: () => now).today();
      expect(restored.ingredients, meals.first.ingredients);
      expect(restored.name, meals.first.name);
      expect(count, 1);
      now = DateTime(2027, 1, 1);
      expect((await daily.today()).id, offlineMeals[1].id);
      expect(count, 2);
    },
  );

  test('Local noon respects the spring and autumn clock changes', () {
    tz.initializeTimeZones();
    final zone = tz.getLocation('Europe/Skopje');
    for (final month in [3, 10]) {
      final day = month == 3 ? 27 : 30;
      final noon = tz.TZDateTime(zone, 2027, month, day, 12);
      expect(nextNoon(noon.subtract(const Duration(minutes: 1))), noon);
      final next = nextNoon(noon);
      expect(next.hour, 12);
      expect(next.day, day + 1);
      expect(next.difference(noon).inHours, month == 3 ? 23 : 25);
    }
  });

  test('Empty API search remains empty and query is URL encoded', () async {
    final api = ApiService(
      client: MockClient((request) async {
        expect(request.url.queryParameters['s'], 'A & B');
        return http.Response('{"meals":null}', 200);
      }),
    );
    expect(await api.searchMeals('A & B', 'Chicken'), isEmpty);
  });

  test('A network failure allows searching and opening offline recipes', () async {
    final api = ApiService(client: MockClient((_) async => throw http.ClientException('offline')));
    final categories = await api.getCategories();
    final meals = await api.getMealsByCategory(categories[1].name);
    final result = await api.searchMeals('HALLOUMI', 'Chicken');
    expect(result.single.id, meals.first.id);
    expect((await api.getMealDetail(result.single.id)).instructions, isNotEmpty);
  });
}
