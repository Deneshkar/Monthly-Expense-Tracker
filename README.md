# 📊 Monthly Expense Tracker

A modern, full-featured personal finance management application built with **Flutter**, **Provider**, and **SQLite**. Effortlessly track your monthly spending, set budget goals, manage loans (borrowed & lent), analyze expense distributions with interactive charts, and export detailed PDF reports.

---

## ✨ Features

- 📊 **Interactive Dashboard**: Real-time overview of monthly total spent, budget remaining, total borrowed, and total lent.
- 💰 **Expense Management**:
  - Add new expenses with amount, category, date, and description.
  - View all expenses with category filtering.
  - **Edit & Update**: Tap on any recent or listed expense to edit its details.
  - Delete expenses with confirmation dialogs.
- 📈 **Visual Analytics**: Interactive pie charts showing spending breakdown per category using `fl_chart`.
- 🤝 **Loan & Debt Tracker**:
  - Track money borrowed from others and money lent to friends/family.
  - Mark loans as **Paid** or **Pending**.
  - Delete or manage loan records easily.
- 📑 **PDF Financial Reports**:
  - Generate clean, printable PDF summaries of your weekly, monthly, or yearly financial activity.
  - Export and share reports using `pdf` and `printing` packages.
- 🔐 **Multi-User Authentication**:
  - Secure local user registration and login.
  - Isolated database records for each user account.
  - Profile customization (update name, email, password).
- ⚙️ **Settings & Customization**:
  - Custom monthly budget target with usage progress bar.
  - Multi-currency support (Rs., $, etc.).
  - Persisted user settings using `shared_preferences`.

---

## 🛠️ Tech Stack & Packages

| Category | Technology / Package | Description |
| :--- | :--- | :--- |
| **Framework** | [Flutter](https://flutter.dev/) | Cross-platform UI toolkit (Dart SDK `^3.12.2`) |
| **State Management** | [`provider`](https://pub.dev/packages/provider) | Reactive state management pattern |
| **Database** | [`sqflite`](https://pub.dev/packages/sqflite) & [`sqflite_common_ffi`](https://pub.dev/packages/sqflite_common_ffi) | Local SQLite relational database |
| **Charts** | [`fl_chart`](https://pub.dev/packages/fl_chart) | Data visualization and pie chart analytics |
| **PDF & Printing** | [`pdf`](https://pub.dev/packages/pdf) & [`printing`](https://pub.dev/packages/printing) | Report document generation and printing service |
| **Storage** | [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Key-value store for app configuration & settings |
| **Utilities** | [`intl`](https://pub.dev/packages/intl) | Date formatting & currency formatting |

---

## 📂 Project Structure

```text
lib/
├── database/
│   └── database_helper.dart      # SQLite database initialization & CRUD operations
├── models/
│   ├── expense.dart              # Expense model schema
│   ├── loan.dart                 # Loan model schema
│   └── user.dart                 # User account model schema
├── providers/
│   ├── auth_provider.dart        # Authentication & session state
│   ├── expense_provider.dart     # Expenses state management & analytics
│   ├── loan_provider.dart        # Loans & debts state management
│   └── settings_provider.dart    # App preferences & budget configuration
├── screens/
│   ├── add_expense_screen.dart   # Add & Edit expense form screen
│   ├── add_loan_screen.dart      # Add loan form screen
│   ├── dashboard_screen.dart     # Main dashboard view
│   ├── edit_profile_screen.dart  # User profile management
│   ├── expenses_screen.dart     # All expenses list & filtering
│   ├── loans_screen.dart        # Loans & debts tracking list
│   ├── login_screen.dart        # User sign-in screen
│   ├── register_screen.dart     # User registration screen
│   ├── reports_screen.dart      # Analytics & PDF export view
│   └── settings_screen.dart     # App settings & configuration
├── services/
│   └── pdf_report_service.dart   # PDF document generation service
├── utils/
│   └── constants.dart            # Category definitions, icons & theme colors
├── widgets/
│   ├── expense_card.dart         # Expense item card widget
│   ├── expense_chart.dart        # Category pie chart widget
│   ├── loan_card.dart            # Loan item card widget
│   └── summary_card.dart         # Dashboard summary card widget
└── main.dart                     # Application entry point & theme provider setup
```

---

## 🚀 Getting Started

### Prerequisites

Ensure you have the following installed on your machine:
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.12.2`)
- [Dart SDK](https://dart.dev/get-dart)
- Android Studio / Xcode / VS Code with Flutter extensions

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/Deneshkar/Monthly-Expense-Tracker.git
   cd Monthly-Expense-Tracker
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the app**:
   - For Mobile (Android Emulator / iOS Simulator):
     ```bash
     flutter run
     ```
   - For Desktop (Windows / macOS / Linux):
     ```bash
     flutter run -d windows
     ```

---

## 🗄️ Database Schema

The app uses SQLite via `DatabaseHelper` to store relational data locally:

- **Users Table**: `id`, `username`, `email`, `password`, `createdAt`
- **Expenses Table**: `id`, `userId`, `amount`, `category`, `description`, `date`, `createdAt`
- **Loans Table**: `id`, `userId`, `personName`, `amount`, `type` (*borrowed* / *lent*), `isPaid`, `date`, `dueDate`, `createdAt`

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for more information.

---

## 👤 Author

Developed by **[Deneshkar](https://github.com/Deneshkar)**.
