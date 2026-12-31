import 'package:shared_preferences/shared_preferences.dart';

import 'local_auth_service.dart';

class AuthSessionService {
  static const _rememberMeKey = 'attirra_remember_me';
  static const _rememberedEmailKey = 'attirra_remembered_email';

  Future<String?> restoreRememberedEmail(LocalAuthService authService) async {
    final preferences = await SharedPreferences.getInstance();
    final shouldRemember = preferences.getBool(_rememberMeKey) ?? false;
    final email = preferences.getString(_rememberedEmailKey);
    if (!shouldRemember ||
        email == null ||
        !await authService.hasAccount(email)) {
      await clear();
      return null;
    }
    return email;
  }

  Future<void> save(String email, {required bool rememberMe}) async {
    if (!rememberMe) {
      await clear();
      return;
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_rememberedEmailKey, email);
    await preferences.setBool(_rememberMeKey, true);
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_rememberMeKey, false);
    await preferences.remove(_rememberedEmailKey);
  }
}
