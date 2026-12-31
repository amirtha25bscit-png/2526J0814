import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AccountCreationResult { created, alreadyExists }

class LocalAuthService {
  static const _accountsKey = 'attirra_local_accounts';

  Future<AccountCreationResult> createAccount({
    required String name,
    required String email,
    required String password,
    String? profileImage,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final accounts = _readAccounts(preferences.getString(_accountsKey));
    final normalizedEmail = email.trim().toLowerCase();
    if (accounts.containsKey(normalizedEmail)) {
      return AccountCreationResult.alreadyExists;
    }

    final salt = _createSalt();
    accounts[normalizedEmail] = {
      'name': name.trim(),
      'email': normalizedEmail,
      'passwordSalt': salt,
      'passwordHash': _hashPassword(salt, password),
      'profileImage': profileImage,
    };
    await preferences.setString(_accountsKey, jsonEncode(accounts));
    return AccountCreationResult.created;
  }

  Future<bool> authenticate({
    required String email,
    required String password,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final account = _readAccounts(
      preferences.getString(_accountsKey),
    )[email.trim().toLowerCase()];
    if (account is! Map<String, dynamic>) return false;

    final salt = account['passwordSalt'];
    final expectedHash = account['passwordHash'];
    if (salt is! String || expectedHash is! String) return false;
    return _hashPassword(salt, password) == expectedHash;
  }

  Future<bool> hasAccount(String email) async {
    final preferences = await SharedPreferences.getInstance();
    return _readAccounts(preferences.getString(_accountsKey))
        .containsKey(email.trim().toLowerCase());
  }

  Map<String, dynamic> _readAccounts(String? raw) {
    if (raw == null) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Stored local account data is invalid.');
    }
    return decoded;
  }

  String _createSalt() {
    final random = Random.secure();
    return List<int>.generate(
      16,
      (_) => random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  String _hashPassword(String salt, String password) {
    return sha256.convert(utf8.encode('$salt:$password')).toString();
  }
}
