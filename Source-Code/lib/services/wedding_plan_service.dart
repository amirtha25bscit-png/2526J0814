import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/wedding_plan.dart';

class WeddingPlanService {
  static const _key = 'attirra_wedding_plan';

  Future<WeddingPlan?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null) return null;
    return WeddingPlan.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> save(WeddingPlan plan) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setString(_key, jsonEncode(plan.toJson()))) {
      throw StateError('Could not save your wedding plan.');
    }
  }
}
