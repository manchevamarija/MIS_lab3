import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<dynamic>> _get(String path, [Map<String, String>? params]) async {
    final uri = Uri.parse('$baseUrl/$path.php').replace(queryParameters: params);
    final response = await http.get(uri).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) throw Exception('HTTP ${response.statusCode}');
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    return data['meals'] ?? data['categories'] ?? [];
  }

  Future<List<Category>> getCategories() async =>
      (await _get('categories')).map((item) => Category.fromJson(item)).toList();

  Future<List<Meal>> getMealsByCategory(String category) async =>
      (await _get('filter', {'c': category})).map((item) => Meal.fromJson(item)).toList();

  Future<List<Meal>> searchMeals(String query, String category) async {
    final meals = await _get('search', {'s': query});
    return meals
        .where((item) => item['strCategory'] == category)
        .map((item) => Meal.fromJson(item))
        .toList();
  }

  Future<MealDetail> getMealDetail(String id) async =>
      MealDetail.fromJson((await _get('lookup', {'i': id})).first);

  Future<MealDetail> getRandomMeal() async => MealDetail.fromJson((await _get('random')).first);

  Future<MealDetail> getDailyMeal() async {
    final prefs = await SharedPreferences.getInstance();
    final date = DateTime.now().toIso8601String().split('T').first;
    final saved = prefs.getString('dailyMeal');
    if (saved != null && saved.startsWith('$date/')) {
      return getMealDetail(saved.split('/').last);
    }
    final meal = await getRandomMeal();
    await prefs.setString('dailyMeal', '$date/${meal.id}');
    return meal;
  }
}
