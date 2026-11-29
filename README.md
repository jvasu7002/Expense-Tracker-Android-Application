# Expense Tracker — Android Application (Flutter + SQLite)

**Auspify Technologies Internship — Task 2**

An offline-first Android Expense Tracker application built with **Flutter**, **Dart**, **Material 3**, and **SQLite (`sqflite`)**. Users can record, view, edit, and delete daily expenses locally on their device without requiring an internet connection.

## Features

- **Dashboard / Home Screen**
  - Displays real-time total spending, current-month spending, total expense count, and recent transactions directly from SQLite.
  - Prominent **Add New Expense** button and quick **View All** navigation to expense history.
  - Automatically refreshes whenever an expense is added, edited, or deleted.
- **Add Expense Screen**
  - Supports title, numeric amount (> 0 validation), 8 categories (`Food`, `Travel`, `Shopping`, `Bills`, `Entertainment`, `Health`, `Education`, `Other`), date picker, and optional notes.
  - Validates all required fields, saves to SQLite, displays a confirmation message, and clears the form.
- **Expense History Screen**
  - Lists all recorded expenses newest-first with category icons, badges, formatted dates, amounts, and notes.
  - Provides **Edit** and **Delete** (with confirmation dialog) actions and a helpful empty state.
- **Edit Expense Screen**
  - Pre-fills existing expense details, validates updates, and persists changes via SQLite `UPDATE`.
- **Offline SQLite Persistence**
  - Parameterized SQLite queries via `sqflite` and `path`, with graceful error handling.

## Project Structure

```text
lib/
├── main.dart
├── models/
│   └── expense.dart
├── database/
│   └── database_helper.dart
├── screens/
│   ├── home_screen.dart
│   ├── add_expense_screen.dart
│   ├── expense_history_screen.dart
│   └── edit_expense_screen.dart
├── widgets/
│   ├── expense_card.dart
│   ├── summary_card.dart
│   └── category_selector.dart
└── utils/
    ├── app_colors.dart
    └── app_constants.dart
```

## Getting Started (Android)

### Prerequisites

- Flutter SDK (`>=3.3.0`)
- Android Studio / Android SDK (API 21+)
- An Android emulator or physical Android device with USB debugging enabled

### Commands

```bash
# 1. Install dependencies
flutter pub get

# 2. Run static analysis
flutter analyze

# 3. Run unit & widget tests
flutter test

# 4. Run on a connected Android device or emulator
flutter run

# 5. Build a release APK (optional)
flutter build apk --release
```
