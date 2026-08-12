import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  double _monthlyBudget = 50000.0;
  String _currency = 'LKR (Rs.)';
  bool _isDarkMode = false;
  
  bool _isLoading = true;

  double get monthlyBudget => _monthlyBudget;
  String get currency => _currency;
  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    _monthlyBudget = prefs.getDouble('monthlyBudget') ?? 50000.0;
    _currency = prefs.getString('currency') ?? 'LKR (Rs.)';
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setMonthlyBudget(double budget) async {
    _monthlyBudget = budget;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('monthlyBudget', budget);
  }

  Future<void> setCurrency(String currency) async {
    _currency = currency;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currency', currency);
  }

  Future<void> toggleDarkMode(bool isDark) async {
    _isDarkMode = isDark;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDark);
  }
}
