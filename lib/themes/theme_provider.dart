import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dark_mode.dart';
import 'light_mode.dart';

class ThemeProvider with ChangeNotifier {
  ThemeData _themeData = lightMode;

  ThemeProvider() {
    _loadTheme(); // Charger le thème sauvegardé au démarrage
  }

  // Getter du thème actif
  ThemeData get themeData => _themeData;

  // Vérifie si on est en dark mode
  bool get isDarkMode => _themeData == darkMode;

  // Setter avec notification UI
  set themeData(ThemeData themeData) {
    _themeData = themeData;
    notifyListeners();
  }

  // Bascule entre clair et sombre, et sauvegarde le choix en SharedPreferences
  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();

    if (_themeData == lightMode) {
      themeData = darkMode;
      await prefs.setBool('isDarkMode', true);
    } else {
      themeData = lightMode;
      await prefs.setBool('isDarkMode', false);
    }
  }

  // Récupère le thème sauvegardé au démarrage pour ne pas perdre le choix de l'utilisateur
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('isDarkMode') ?? false;

    _themeData = isDark ? darkMode : lightMode;
    notifyListeners();
  }
}
