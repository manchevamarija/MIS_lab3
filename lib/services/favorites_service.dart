import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class FavoritesService extends ChangeNotifier {
  static const _key = 'favorites';
  final SharedPreferences _prefs;
  final _meals = <String, Meal>{};

  FavoritesService(this._prefs) {
    for (final item in _prefs.getStringList(_key) ?? <String>[]) {
      final meal = Meal.fromJson(jsonDecode(item));
      _meals[meal.id] = meal;
    }
  }

  List<Meal> get meals => _meals.values.toList().reversed.toList();
  bool contains(String id) => _meals.containsKey(id);

  Future<void> toggle(Meal meal) async {
    if (_meals.remove(meal.id) == null) {
      _meals[meal.id] = Meal(id: meal.id, name: meal.name, image: meal.image);
    }
    notifyListeners();
    final saved = await _prefs.setStringList(
      _key,
      _meals.values.map((item) => jsonEncode(item)).toList(),
    );
    if (!saved) throw StateError('Неуспешно зачувување');
  }
}
