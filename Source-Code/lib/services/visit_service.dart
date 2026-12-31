import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/wedding_visit.dart';

class VisitService {
  static const _key = 'attirra_wedding_visits';

  Future<List<WeddingVisit>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getStringList(_key) ?? [];
    final visits = saved
        .map(
          (item) =>
              WeddingVisit.fromJson(jsonDecode(item) as Map<String, dynamic>),
        )
        .toList();
    visits.sort((left, right) => left.date.compareTo(right.date));
    return visits;
  }

  Future<void> save(WeddingVisit visit) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getStringList(_key) ?? [];
    final index = saved.indexWhere((item) {
      final decoded = jsonDecode(item) as Map<String, dynamic>;
      return decoded['id'] == visit.id;
    });
    final encoded = jsonEncode(visit.toJson());
    if (index == -1) {
      saved.add(encoded);
    } else {
      saved[index] = encoded;
    }
    if (!await preferences.setStringList(_key, saved)) {
      throw StateError('Could not save this visit.');
    }
  }

  Future<void> delete(String id) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getStringList(_key) ?? [];
    saved.removeWhere((item) {
      final decoded = jsonDecode(item) as Map<String, dynamic>;
      return decoded['id'] == id;
    });
    if (!await preferences.setStringList(_key, saved)) {
      throw StateError('Could not remove this visit.');
    }
  }
}
