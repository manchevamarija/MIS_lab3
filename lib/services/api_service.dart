import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  final http.Client _client;
  DateTime? _retryAfter;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  // Use a small TheMealDB sample when the service is unreachable.
  late final Future<Map<String, dynamic>> _samples = rootBundle
      .loadString('assets/samples.json')
      .then((value) => jsonDecode(value) as Map<String, dynamic>);

  Future<List<dynamic>> _get(String path, [Map<String, String>? params]) async {
    if (!(_retryAfter?.isAfter(DateTime.now()) ?? false)) {
      try {
        final uri = Uri.parse('$baseUrl/$path.php').replace(queryParameters: params);
        final response = await _client.get(uri).timeout(const Duration(seconds: 8));
        if (response.statusCode != 200) {
          throw http.ClientException('HTTP ${response.statusCode}', uri);
        }
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['meals'] ?? data['categories'] ?? [];
      } on Exception {
        _retryAfter = DateTime.now().add(const Duration(seconds: 30));
      }
    }
    final data = await _samples;
    final List meals = data['meals'];
    switch (path) {
      case 'categories':
        return data['categories'];
      case 'filter':
        return meals.where((m) => m['strCategory'] == params!['c']).toList();
      case 'search':
        final query = params!['s']!.toLowerCase();
        return meals.where((m) => m['strMeal'].toLowerCase().contains(query)).toList();
      case 'lookup':
        return meals.where((m) => m['idMeal'] == params!['i']).toList();
      case 'random':
        return [meals[Random().nextInt(meals.length)]];
      default:
        throw ArgumentError(path);
    }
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
}
