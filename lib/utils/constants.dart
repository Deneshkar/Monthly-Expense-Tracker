import 'package:flutter/material.dart';

class AppColors {
  // iOS System Colors
  static const Color primary = Color(0xFF007AFF);
  static const Color primaryDark = Color(0xFF0056CC);
  static const Color accent = Color(0xFFFF2D55);

  // iOS System Background Colors
  static const Color backgroundLight = Color(0xFFF2F2F7);
  static const Color backgroundDark = Color(0xFF000000);
  static const Color cardLight = Colors.white;
  static const Color cardDark = Color(0xFF1C1C1E);
  static const Color textLight = Color(0xFF1C1C1E);
  static const Color textDark = Color(0xFFE5E5EA);

  // iOS Semantic Colors
  static const Color success = Color(0xFF34C759);
  static const Color error = Color(0xFFFF3B30);
  static const Color warning = Color(0xFFFF9500);
  static const Color info = Color(0xFF5AC8FA);

  // iOS Gray Scale
  static const Color systemGray = Color(0xFF8E8E93);
  static const Color systemGray2 = Color(0xFFAEAEB2);
  static const Color systemGray3 = Color(0xFFC7C7CC);
  static const Color systemGray4 = Color(0xFFD1D1D6);
  static const Color systemGray5 = Color(0xFFE5E5EA);
  static const Color systemGray6 = Color(0xFFF2F2F7);

  // iOS Separators & Labels
  static const Color separator = Color(0xFF3C3C43);
  static const Color separatorLight = Color(0xFFC6C6C8);
  static const Color secondaryLabel = Color(0xFF8E8E93);
  static const Color tertiaryLabel = Color(0xFFAEAEB2);
  static const Color quaternaryLabel = Color(0xFFC7C7CC);

  // iOS Fill Colors
  static const Color systemFill = Color(0xFF78788033);
  static const Color secondarySystemFill = Color(0xFF78788028);
  static const Color tertiarySystemFill = Color(0xFF7676801F);

  // iOS Grouped Backgrounds
  static const Color secondarySystemGroupedBackground = Color(0xFFF2F2F7);
  static const Color tertiarySystemGroupedBackground = Color(0xFFFFFFFF);

  // iOS Tint Colors
  static const Color systemBlue = Color(0xFF007AFF);
  static const Color systemGreen = Color(0xFF34C759);
  static const Color systemIndigo = Color(0xFF5856D6);
  static const Color systemOrange = Color(0xFFFF9500);
  static const Color systemPink = Color(0xFFFF2D55);
  static const Color systemPurple = Color(0xFFAF52DE);
  static const Color systemRed = Color(0xFFFF3B30);
  static const Color systemTeal = Color(0xFF5AC8FA);
  static const Color systemYellow = Color(0xFFFFCC00);
}

class AppTypography {
  static const String fontFamily = 'Inter';

  // iOS-style font sizes
  static const double largeTitle = 34;
  static const double title1 = 28;
  static const double title2 = 22;
  static const double title3 = 20;
  static const double headline = 17;
  static const double body = 17;
  static const double callout = 16;
  static const double subhead = 15;
  static const double footnote = 13;
  static const double caption1 = 12;
  static const double caption2 = 11;

  // iOS-style text styles for light theme
  static const TextStyle largeTitleStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: largeTitle,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.37,
    color: AppColors.textLight,
  );

  static const TextStyle title1Style = TextStyle(
    fontFamily: fontFamily,
    fontSize: title1,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.36,
    color: AppColors.textLight,
  );

  static const TextStyle title2Style = TextStyle(
    fontFamily: fontFamily,
    fontSize: title2,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.35,
    color: AppColors.textLight,
  );

  static const TextStyle title3Style = TextStyle(
    fontFamily: fontFamily,
    fontSize: title3,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.38,
    color: AppColors.textLight,
  );

  static const TextStyle headlineStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: headline,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.41,
    color: AppColors.textLight,
  );

  static const TextStyle bodyStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: body,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.41,
    color: AppColors.textLight,
  );

  static const TextStyle calloutStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: callout,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.32,
    color: AppColors.textLight,
  );

  static const TextStyle subheadStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: subhead,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.24,
    color: AppColors.textLight,
  );

  static const TextStyle footnoteStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: footnote,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.08,
    color: AppColors.secondaryLabel,
  );

  static const TextStyle captionStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: caption1,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    color: AppColors.tertiaryLabel,
  );
}

String getCurrencySymbol(String currency) {
  if (currency.contains('Rs.') || currency.contains('LKR')) return 'Rs. ';
  if (currency.contains('USD') || currency.contains('\$')) return '\$ ';
  if (currency.contains('EUR') || currency.contains('€')) return '€ ';
  if (currency.contains('GBP') || currency.contains('£')) return '£ ';
  return '\$ ';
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

  static Color getCategoryColor(String category) {
    switch (category) {
      case food:
        return const Color(0xFFFF9500);
      case transport:
        return const Color(0xFF5AC8FA);
      case education:
        return const Color(0xFF5856D6);
      case shopping:
        return const Color(0xFFFF2D55);
      case entertainment:
        return const Color(0xFFAF52DE);
      case bills:
        return const Color(0xFFFF3B30);
      case health:
        return const Color(0xFF34C759);
      case 'Money Lent':
        return const Color(0xFF007AFF);
      case 'Loan Return':
        return const Color(0xFF34C759);
      case 'Loan Received Back':
        return const Color(0xFF34C759);
      case other:
      default:
        return const Color(0xFF8E8E93);
    }
  }

  static IconData getIconForCategory(String category) {
    switch (category) {
      case food:
        return Icons.restaurant_rounded;
      case transport:
        return Icons.directions_bus_rounded;
      case education:
        return Icons.menu_book_rounded;
      case shopping:
        return Icons.shopping_bag_rounded;
      case entertainment:
        return Icons.movie_rounded;
      case bills:
        return Icons.receipt_long_rounded;
      case health:
        return Icons.local_hospital_rounded;
      case 'Money Lent':
        return Icons.arrow_upward_rounded;
      case 'Loan Return':
        return Icons.replay_rounded;
      case 'Loan Received Back':
        return Icons.savings_rounded;
      case other:
      default:
        return Icons.category_rounded;
    }
  }
}

// iOS-style decorative border radius
class AppRadius {
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double extraLarge = 20;
  static const double card = 12;
}

// iOS-style spacing
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;
}
