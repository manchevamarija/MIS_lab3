import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meal_recipes/main.dart';
import 'package:meal_recipes/services/api_service.dart';
import 'package:meal_recipes/services/daily_recipe_service.dart';
import 'package:meal_recipes/services/favorites_service.dart';
import 'package:meal_recipes/services/notification_service.dart';
import 'package:meal_recipes/widgets/meal_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoNotifications extends NotificationService {
  @override
  Future<void> initialize(VoidCallback openRecipe) async {}
}

void main() {
  final samples = jsonDecode(File('assets/samples.json').readAsStringSync());
  final meal = samples['meals'].first;
  Future<void> launch(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final api = ApiService(
      client: MockClient((request) async {
        final data = request.url.path.endsWith('categories.php')
            ? {
                'categories': [samples['categories'][1]],
              }
            : {
                'meals': [meal],
              };
        return http.Response.bytes(utf8.encode(jsonEncode(data)), 200);
      }),
    );
    await tester.pumpWidget(
      MyApp(
        api: api,
        favorites: FavoritesService(prefs),
        daily: DailyRecipeService(api, prefs),
        notifications: _NoNotifications(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Categories first, with a favorite button on the daily recipe', (tester) async {
    await launch(tester);
    expect(find.text('Категории на јадења'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Chicken'), findsOneWidget);
    await tester.tap(find.byTooltip('Омилен рецепт'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Омилени рецепти'));
    await tester.pumpAndSettle();
    expect(find.text(meal['strMeal']), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Save from the grid, open favorites and remove from details', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Chicken'));
    await tester.pumpAndSettle();
    expect(find.text('Пребарај јадење'), findsOneWidget);
    await tester.tap(find.byTooltip('Омилен рецепт'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(FavoritesService(prefs).meals.single.id, meal['idMeal']);
    await tester.tap(find.byTooltip('Омилени рецепти'));
    await tester.pumpAndSettle();
    expect(find.byType(MealCard), findsOneWidget);
    await tester.tap(find.byType(MealCard));
    await tester.pumpAndSettle();
    expect(find.text('Состојки'), findsOneWidget);
    await tester.tap(find.byTooltip('Зачуван во омилени'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Нема омилени рецепти'), findsOneWidget);
    expect(FavoritesService(prefs).meals, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
