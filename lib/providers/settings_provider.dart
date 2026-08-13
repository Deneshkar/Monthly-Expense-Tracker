import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class SettingsProvider extends ChangeNotifier {
  double _monthlyBudget = 50000.0;
  String _currency = 'LKR (Rs.)';
  bool _isDarkMode = false;
  
  bool _isDailyReminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  
  bool _isLoading = true;

  double get monthlyBudget => _monthlyBudget;
  String get currency => _currency;
  bool get isDarkMode => _isDarkMode;
  bool get isDailyReminderEnabled => _isDailyReminderEnabled;
  TimeOfDay get reminderTime => _reminderTime;
  bool get isLoading => _isLoading;

  int? _currentUserId;

  SettingsProvider() {
    _loadSettings();
  }

  void updateUserId(int? userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      _loadSettings();
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    final budgetKey = _currentUserId != null ? 'monthlyBudget_$_currentUserId' : 'monthlyBudget';
    final currencyKey = _currentUserId != null ? 'currency_$_currentUserId' : 'currency';
    
    final globalBudget = prefs.getDouble('monthlyBudget');
    final globalCurrency = prefs.getString('currency');

    _monthlyBudget = prefs.getDouble(budgetKey) ?? globalBudget ?? 50000.0;
    _currency = prefs.getString(currencyKey) ?? globalCurrency ?? 'LKR (Rs.)';
    _isDarkMode = prefs.getBool('isDarkMode') ?? false; // Dark mode can remain global
    
    _isDailyReminderEnabled = prefs.getBool('isDailyReminderEnabled') ?? false;
    final storedHour = prefs.getInt('reminderTimeHour') ?? 20;
    final storedMinute = prefs.getInt('reminderTimeMinute') ?? 0;
    _reminderTime = TimeOfDay(hour: storedHour, minute: storedMinute);
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setMonthlyBudget(double budget) async {
    _monthlyBudget = budget;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    final budgetKey = _currentUserId != null ? 'monthlyBudget_$_currentUserId' : 'monthlyBudget';
    await prefs.setDouble(budgetKey, budget);
  }

  Future<void> setCurrency(String currency) async {
    _currency = currency;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    final currencyKey = _currentUserId != null ? 'currency_$_currentUserId' : 'currency';
    await prefs.setString(currencyKey, currency);
  }

  Future<void> toggleDarkMode(bool isDark) async {
    _isDarkMode = isDark;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDark);
  }

  Future<void> setDailyReminderEnabled(bool isEnabled) async {
    _isDailyReminderEnabled = isEnabled;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDailyReminderEnabled', isEnabled);
    
    if (isEnabled) {
      await NotificationService().scheduleDailyReminder(_reminderTime);
    } else {
      await NotificationService().cancelDailyReminder();
    }
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    _reminderTime = time;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('reminderTimeHour', time.hour);
    await prefs.setInt('reminderTimeMinute', time.minute);
    
    if (_isDailyReminderEnabled) {
      await NotificationService().scheduleDailyReminder(time);
    }
  }
}
