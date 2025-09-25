import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isAuthenticated = false;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;

  // Demo users for testing
  final List<User> _demoUsers = [
    User(email: 'admin@example.com', password: 'admin123', name: 'Admin User'),
    User(email: 'user@example.com', password: 'user123', name: 'Demo User'),
  ];

  Future<void> checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('user_email');
    final name = prefs.getString('user_name');

    if (email != null && name != null) {
      _currentUser = User(email: email, password: '', name: name);
      _isAuthenticated = true;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      // Check against demo users
      final user = _demoUsers.firstWhere(
        (u) => u.email == email && u.password == password,
        orElse: () => throw Exception('Invalid credentials'),
      );

      _currentUser = user;
      _isAuthenticated = true;

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', user.email);
      await prefs.setString('user_name', user.name);

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    _currentUser = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      // In a real app, this would call an API
      final newUser = User(email: email, password: password, name: name);
      _demoUsers.add(newUser);

      _currentUser = newUser;
      _isAuthenticated = true;

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', newUser.email);
      await prefs.setString('user_name', newUser.name);

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
