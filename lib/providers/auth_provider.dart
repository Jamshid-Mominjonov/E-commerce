import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/jwt.dart';
import '../data/models/models.dart';
import '../data/services/auth_service.dart';
import '../data/services/user_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthService authService,
    required UserService userService,
    required SharedPreferences prefs,
  }) : _authService = authService,
       _userService = userService,
       _prefs = prefs {
    token = _prefs.getString(_tokenKey);
    final userId = _prefs.getInt(_userKey);
    if (token != null && userId != null) _restore(userId);
  }

  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user_id';

  final AuthService _authService;
  final UserService _userService;
  final SharedPreferences _prefs;

  String? token;
  User? user;
  bool loading = false;
  String? error;

  bool get isLoggedIn => token != null;

  Future<void> _restore(int userId) async {
    try {
      user = await _userService.getUser(userId);
      notifyListeners();
    } catch (_) {}
  }

  Future<User?> _resolveUser(String token, String username) async {
    final id = userIdFromToken(token);
    if (id != null) {
      try {
        return await _userService.getUser(id);
      } catch (_) {}
    }
    final users = await _userService.getUsers();
    for (final u in users) {
      if (u.username == username) return u;
    }
    return null;
  }

  Future<bool> login(String username, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final auth = await _authService.login(
        LoginRequest(username: username.trim(), password: password),
      );
      token = auth.token;
      user = await _resolveUser(auth.token, username.trim());
      await _prefs.setString(_tokenKey, auth.token);
      if (user != null) await _prefs.setInt(_userKey, user!.id);
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<String?> checkAvailability({
    required String username,
    required String email,
  }) async {
    final users = await _userService.getUsers();
    final name = username.trim().toLowerCase();
    final mail = email.trim().toLowerCase();
    if (users.any((u) => u.username.toLowerCase() == name)) {
      return 'This username is already taken';
    }
    if (users.any((u) => u.email.toLowerCase() == mail)) {
      return 'This email is already registered';
    }
    return null;
  }

  Future<int> register(User newUser) async {
    final problem = await checkAvailability(
      username: newUser.username,
      email: newUser.email,
    );
    if (problem != null) throw Exception(problem);
    final response = await _userService.addUser(newUser);
    return (response['id'] as num?)?.toInt() ?? 0;
  }

  Future<User?> findByEmail(String email) async {
    final mail = email.trim().toLowerCase();
    final users = await _userService.getUsers();
    for (final u in users) {
      if (u.email.toLowerCase() == mail) return u;
    }
    return null;
  }

  Future<void> resetPassword(int userId, String password) async {
    await _userService.patchUser(userId, {'password': password});
  }

  Future<void> updateProfile(User updated) async {
    await _userService.updateUser(updated);
    user = updated;
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    final current = user;
    if (current == null) return;
    await _userService.deleteUser(current.id);
    await logout();
  }

  Future<void> logout() async {
    token = null;
    user = null;
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userKey);
    notifyListeners();
  }
}
