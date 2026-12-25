import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  Future<bool> login(String username, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final auth = await _authService.login(
        LoginRequest(username: username.trim(), password: password),
      );
      final users = await _userService.getUsers();
      final match = users.where((u) => u.username == username.trim());
      token = auth.token;
      user = match.isEmpty ? null : match.first;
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

  Future<int> register(User newUser) async {
    final response = await _userService.addUser(newUser);
    return (response['id'] as num?)?.toInt() ?? 0;
  }

  Future<void> logout() async {
    token = null;
    user = null;
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userKey);
    notifyListeners();
  }
}
