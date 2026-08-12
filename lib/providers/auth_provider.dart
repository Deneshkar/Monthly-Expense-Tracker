import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../database/database_helper.dart';

class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  User? get currentUser => _currentUser;

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _loadUserSession();
  }

  // Load session from SharedPreferences on app startup
  Future<void> _loadUserSession() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

    if (_isLoggedIn) {
      final email = prefs.getString('userEmail');
      if (email != null) {
        _currentUser = await DatabaseHelper.instance.getUserByEmail(email);
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  // Register a new user
  Future<String?> register(String username, String email, String password) async {
    try {
      final existingUser = await DatabaseHelper.instance.getUserByEmail(email);
      if (existingUser != null) {
        return 'An account with this email already exists.';
      }

      final newUser = User(
        username: username,
        email: email,
        password: password,
      );

      final createdUser = await DatabaseHelper.instance.createUser(newUser);
      await _saveSession(createdUser);
      return null; // Success (no error message)
    } catch (e) {
      return 'Registration failed. Please try again.';
    }
  }

  // Log in an existing user
  Future<String?> login(String email, String password) async {
    try {
      final user = await DatabaseHelper.instance.loginUser(email, password);
      if (user == null) {
        return 'Invalid email or password.';
      }

      await _saveSession(user);
      return null; // Success (no error message)
    } catch (e) {
      return 'Login failed. Please try again.';
    }
  }

  // Save session details to SharedPreferences
  Future<void> _saveSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userEmail', user.email);

    _currentUser = user;
    _isLoggedIn = true;
    notifyListeners();
  }

  // Update Profile
  Future<String?> updateProfile(String username, String email, String password) async {
    if (_currentUser == null) return 'No user logged in.';
    try {
      // Check if email changed and if the new email is already taken
      if (email != _currentUser!.email) {
        final existing = await DatabaseHelper.instance.getUserByEmail(email);
        if (existing != null) {
          return 'An account with this email already exists.';
        }
      }

      final updatedUser = _currentUser!.copyWith(
        username: username,
        email: email,
        password: password,
      );

      await DatabaseHelper.instance.updateUser(updatedUser);
      await _saveSession(updatedUser);
      return null;
    } catch (e) {
      return 'Failed to update profile.';
    }
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('userEmail');

    _currentUser = null;
    _isLoggedIn = false;
    notifyListeners();
  }
}
