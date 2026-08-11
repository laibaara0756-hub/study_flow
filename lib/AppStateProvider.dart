import 'package:flutter/material.dart';

class AppStateProvider extends ChangeNotifier {
  // ── 1. Locale (Language) State ──
  // Default language humne English ('en') rakhi hai
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  // Language badalne ka function
  void setLocale(Locale newLocale) {
    // Agar pehle se wahi language select hai toh dubara update nahi karega (Performance optimization)
    if (_locale == newLocale) return;

    _locale = newLocale;
    notifyListeners(); // Pure app ko batata hai ke language change ho gayi hai
  }

  // ── 2. Theme (Dark/Light) State ──
  // Default theme humne Dark Mode rakhi hai
  bool _isDarkMode = true;

  bool get isDarkMode => _isDarkMode;

  // Theme toggle (switch) karne ka function
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners(); // Pure app ko batata hai ke theme change ho gayi hai
  }

  // Direct specific theme set karne ke liye
  void setThemeMode(bool isDark) {
    if (_isDarkMode == isDark) return;
    _isDarkMode = isDark;
    notifyListeners();
  }

  // ── 3. Student State (Name & Score) ──
  // Default values jo humne localizations ke fallback ke liye set ki hain
  String _studentName = "Laiba Sabir";
  int _averageScore = 85;

  String get studentName => _studentName;
  int get averageScore => _averageScore;


  void updateName(String newName) {
    if (_studentName == newName) return;
    _studentName = newName;
    notifyListeners();
  }


  void updateScore(int newScore) {
    if (_averageScore == newScore) return;
    _averageScore = newScore;
    notifyListeners();
  }
}