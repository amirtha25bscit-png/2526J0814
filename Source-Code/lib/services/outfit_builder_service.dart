import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/outfit_look.dart';

class OutfitBuilderService {
  static const _key = 'attirra_outfit_look';
  static const _favoritePalettesKey = 'attirra_favorite_color_palettes';

  Future<OutfitLook?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null) return null;
    return OutfitLook.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> save(OutfitLook look) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setString(_key, jsonEncode(look.toJson()))) {
      throw StateError('Could not save your outfit.');
    }
  }

  Future<Set<String>> loadFavoritePaletteIds() async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getStringList(_favoritePalettesKey) ?? const [])
        .toSet();
  }

  Future<void> saveFavoritePaletteIds(Set<String> paletteIds) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setStringList(
      _favoritePalettesKey,
      paletteIds.toList(),
    )) {
      throw StateError('Could not save your favourite palettes.');
    }
  }
}
