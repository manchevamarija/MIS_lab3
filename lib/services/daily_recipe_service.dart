import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal_detail.dart';
import 'api_service.dart';

class DailyRecipeService {
  final ApiService _api;
  final SharedPreferences _prefs;
  final DateTime Function() _now;
  static const _key = 'daily_meal_v2';
  Future<MealDetail>? _loading;
  String? _date;

  DailyRecipeService(this._api, this._prefs, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  // The home card and a notification tap can request the same meal together.
  Future<MealDetail> today() {
    final date = _now().toIso8601String().split('T').first;
    if (_date != date) {
      _date = date;
      _loading = null;
    }
    return _loading ??= _load(date);
  }

  Future<MealDetail> _load(String date) async {
    try {
      final raw = _prefs.getString(_key);
      if (raw != null) {
        final data = jsonDecode(raw);
        if (data['date'] == date) return MealDetail.fromJson(data['meal']);
      }
      final meal = await _api.getRandomMeal();
      if (_date == date) {
        await _prefs.setString(_key, jsonEncode({'date': date, 'meal': meal}));
      }
      return meal;
    } catch (_) {
      if (_date == date) _loading = null;
      rethrow;
    }
  }
}
