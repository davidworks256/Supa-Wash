import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import '../repositories/auth_repository.dart';

class AuthVM extends ChangeNotifier {
  AuthVM._(this._repo);

  static Future<AuthVM> create(SharedPreferences prefs) async {
    final repo = AuthRepository(prefs);
    await repo.ensureSeed();
    return AuthVM._(repo).._user = await repo.restoreSession();
  }

  final AuthRepository _repo;
  User? _user;
  bool _busy = false;

  User? get user => _user;
  bool get signedIn => _user != null;
  bool get busy => _busy;

  Future<String?> signIn(String identifier, String password) async {
    _busy = true;
    notifyListeners();
    final result = await _repo.signIn(identifier, password);
    _user = result.user;
    _busy = false;
    notifyListeners();
    return result.error;
  }

  Future<String?> signUp({
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) async {
    _busy = true;
    notifyListeners();
    final result = await _repo.signUp(
      fullName: fullName,
      phone: phone,
      email: email,
      password: password,
    );
    _user = result.user;
    _busy = false;
    notifyListeners();
    return result.error;
  }

  Future<String?> updatePersonalDetails({
    required String fullName,
    required String phone,
    String? email,
  }) async {
    final current = _user;
    if (current == null) {
      throw StateError('Cannot update personal details while signed out.');
    }
    final updated = User(
      id: current.id,
      fullName: fullName,
      phone: phone,
      email: email,
      createdAt: current.createdAt,
    );
    final error = await _repo.updateUser(updated);
    if (error != null) return error;
    _user = updated;
    notifyListeners();
    return null;
  }

  Future<void> signOut() async {
    await _repo.signOut();
    _user = null;
    notifyListeners();
  }
}
