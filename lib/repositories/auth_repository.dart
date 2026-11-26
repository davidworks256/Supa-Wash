import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

class AuthResult {
  const AuthResult.success(this.user) : error = null;
  const AuthResult.failure(this.error) : user = null;

  final User? user;
  final String? error;
}

/// Mock account store on SharedPreferences. Passwords are stored in plain
/// text — acceptable for a course demo app with no real accounts, never do
/// this in production.
class AuthRepository {
  AuthRepository(this._prefs);

  static const _accountsKey = 'sw.accounts'; // {identifier: {user, password}}
  static const _sessionKey = 'sw.session'; // userId of signed-in account

  final SharedPreferences _prefs;

  Map<String, dynamic> get _accounts => {
    ...?(_prefs.getString(_accountsKey) != null
        ? Map<String, dynamic>.from(
            jsonDecode(_prefs.getString(_accountsKey)!) as Map,
          )
        : null),
  };

  Future<void> _saveAccounts(Map<String, dynamic> accounts) =>
      _prefs.setString(_accountsKey, jsonEncode(accounts));

  /// Seeds the demo account (wireframe phone 772123456) on first launch.
  Future<void> ensureSeed() async {
    if (_prefs.containsKey(_accountsKey)) return;
    final seedUser = User(
      id: 'u_brian',
      fullName: 'Brian Kigozi',
      phone: '772123456',
      email: 'brian.kigozi@gmail.com',
      createdAt: DateTime.now().subtract(const Duration(days: 40)),
    );
    await _saveAccounts({
      '772123456': {'user': seedUser.toJson(), 'password': 'KampalaWash2025'},
      'brian.kigozi@gmail.com': {
        'user': seedUser.toJson(),
        'password': 'KampalaWash2025',
      },
    });
  }

  Future<AuthResult> signIn(String identifier, String password) async {
    final key = identifier.trim();
    final entry = _accounts[key];
    if (entry == null || entry['password'] != password) {
      return const AuthResult.failure('Incorrect phone number or password');
    }
    final user = User.fromJson(entry['user'] as Map<String, dynamic>);
    await _prefs.setString(_sessionKey, user.id);
    return AuthResult.success(user);
  }

  Future<AuthResult> signUp({
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) async {
    final accounts = _accounts;
    if (accounts.containsKey(phone)) {
      return const AuthResult.failure(
        'An account with this phone number already exists',
      );
    }
    if (email != null && email.isNotEmpty && accounts.containsKey(email)) {
      return const AuthResult.failure('This email is already registered');
    }
    final user = User(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName.trim(),
      phone: phone,
      email: (email == null || email.isEmpty) ? null : email.trim(),
      createdAt: DateTime.now(),
    );
    accounts[phone] = {'user': user.toJson(), 'password': password};
    if (user.email != null) {
      accounts[user.email!] = {'user': user.toJson(), 'password': password};
    }
    await _saveAccounts(accounts);
    await _prefs.setString(_sessionKey, user.id);
    return AuthResult.success(user);
  }

  Future<User?> restoreSession() async {
    final userId = _prefs.getString(_sessionKey);
    if (userId == null) return null;
    for (final entry in _accounts.values) {
      final user = User.fromJson(
        (entry as Map)['user'] as Map<String, dynamic>,
      );
      if (user.id == userId) return user;
    }
    return null;
  }

  /// Update profile details and replace this user's phone/email sign-in keys.
  Future<String?> updateUser(User updated) async {
    final accounts = _accounts;
    final identifiers = <String>[];
    String? password;
    for (final entry in accounts.entries) {
      final account = entry.value as Map<String, dynamic>;
      final existing = User.fromJson(account['user'] as Map<String, dynamic>);
      if (existing.id == updated.id) {
        identifiers.add(entry.key);
        password ??= account['password'] as String?;
      }
    }

    if (identifiers.isEmpty || password == null) {
      throw StateError(
        'Cannot update account ${updated.id}: account not found.',
      );
    }

    final phoneOwner = accounts[updated.phone];
    if (phoneOwner != null && !identifiers.contains(updated.phone)) {
      return 'An account with this phone number already exists';
    }

    final emailInput = updated.email?.trim() ?? '';
    final email = emailInput.isEmpty ? null : emailInput;
    if (email != null &&
        accounts[email] != null &&
        !identifiers.contains(email)) {
      return 'This email is already registered';
    }

    final savedUser = User(
      id: updated.id,
      fullName: updated.fullName.trim(),
      phone: updated.phone,
      email: email,
      createdAt: updated.createdAt,
    );
    for (final identifier in identifiers) {
      accounts.remove(identifier);
    }
    final savedAccount = {'user': savedUser.toJson(), 'password': password};
    accounts[savedUser.phone] = savedAccount;
    if (savedUser.email != null) accounts[savedUser.email!] = savedAccount;

    await _saveAccounts(accounts);
    return null;
  }

  Future<void> signOut() => _prefs.remove(_sessionKey);
}
