import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF3F51B5); // Indigo
  static const Color primaryDark = Color(0xFF303F9F);
  static const Color accent = Color(0xFFFF4081); // Pink
  static const Color backgroundLight = Color(0xFFF5F5F6);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color cardLight = Colors.white;
  static const Color cardDark = Color(0xFF1E1E1E);
  static const Color textLight = Color(0xFF212121);
  static const Color textDark = Color(0xFFE0E0E0);
  
  static const Color success = Color(0xFF4CAF50); // Green
  static const Color error = Color(0xFFF44336);   // Red
  static const Color warning = Color(0xFFFFC107); // Amber
}

class AppCategories {
  static const String food = 'Food';
  static const String transport = 'Transport';
  static const String education = 'Education';
  static const String shopping = 'Shopping';
  static const String entertainment = 'Entertainment';
  static const String bills = 'Bills';
  static const String health = 'Health';
  static const String other = 'Other';

  static const List<String> all = [
    food,
    transport,
    education,
    shopping,
    entertainment,
    bills,
    health,
    other,
  ];

  static IconData getIconForCategory(String category) {
    switch (category) {
      case food:
        return Icons.restaurant;
      case transport:
        return Icons.directions_bus;
      case education:
        return Icons.menu_book;
      case shopping:
        return Icons.shopping_bag;
      case entertainment:
        return Icons.movie;
      case bills:
        return Icons.receipt;
      case health:
        return Icons.local_hospital;
      case 'Money Lent':
        return Icons.arrow_upward;
      case 'Loan Return':
        return Icons.replay;
      case 'Loan Received Back':
        return Icons.savings;
      case other:
      default:
        return Icons.category;
    }
  }
}
