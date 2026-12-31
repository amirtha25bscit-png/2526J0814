import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeSettingsService {
  static const _key = 'attirra_theme_mode';

  Future<ThemeMode> load() async {
    final preferences = await SharedPreferences.getInstance();
    final savedMode = preferences.getString(_key);
    return ThemeMode.values
            .where((mode) => mode.name == savedMode)
            .firstOrNull ??
        ThemeMode.system;
  }

  Future<void> save(ThemeMode mode) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setString(_key, mode.name)) {
      throw StateError('Could not save your theme preference.');
    }
  }
}
