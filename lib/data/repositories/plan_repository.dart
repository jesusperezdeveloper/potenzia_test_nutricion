import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/weekly_plan.dart';

class PlanRepository {
  static const _key = 'weekly_plan';

  Future<WeeklyPlan?> get() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    return WeeklyPlan.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> save(WeeklyPlan plan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(plan.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
