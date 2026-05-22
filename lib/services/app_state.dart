import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:app_budget/models/expense.dart';

class AppState extends ChangeNotifier {
  List<Expense> _expenses = [];
  bool _isDarkMode = false;
  String _currency = '€';

  late Database _db;
  bool _isInitialized = false; // Nouvel état

  List<Expense> get expenses => _expenses;

  bool get isDarkMode => _isDarkMode;

  String get currency => _currency;

  bool get isInitialized => _isInitialized; // Getter

  Future<void> init() async {
    if (kIsWeb) {
      // 1. On remplit avec des fausses données pour tester le visuel
      _expenses = [
        Expense(
          id: 1,
          amount: 15.50,
          category: "Alimentation",
          date: DateTime.now(),
        ),
        Expense(
          id: 2,
          amount: 45.00,
          category: "Transport",
          date: DateTime.now().subtract(Duration(days: 1)),
        ),
        Expense(
          id: 3,
          amount: 120.00,
          category: "Loisirs",
          date: DateTime.now().subtract(Duration(days: 2)),
        ),
      ];
      _isDarkMode = false;
      _currency = "€";

      print("Mode Web : Données de test chargées !");
      notifyListeners();
      return; // On stoppe ici pour ne pas crash sur SQLite
    }

    try {
      _db = await openDatabase(
        join(await getDatabasesPath(), 'budget.db'),
        onCreate: (db, version) => db.execute(
          'CREATE TABLE expenses(id INTEGER PRIMARY KEY AUTOINCREMENT, amount REAL, category TEXT, date TEXT)',
        ),
        version: 1,
      );
      await loadSettings();
      await refreshExpenses();
    } catch (e) {
      debugPrint("Erreur init: $e");
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> refreshExpenses() async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query(
        'expenses',
        orderBy: 'date DESC',
      );
      _expenses = maps.map((e) => Expense.fromMap(e)).toList();
      debugPrint(
        "Dépenses chargées: ${_expenses.length}",
      ); // Vérifiez votre console !
      notifyListeners();
    } catch (e) {
      debugPrint("Erreur refresh: $e");
    }
  }

  Future<void> addExpense(Expense e) async {
    if (kIsWeb) {
      // On crée un ID unique basé sur l'heure actuelle pour éviter les doublons
      final newExpense = Expense(
        id: DateTime.now().millisecondsSinceEpoch,
        amount: e.amount,
        category: e.category,
        date: e.date,
      );
      _expenses.insert(0, newExpense); // Ajoute en haut de la liste
      notifyListeners();
      return;
    }
    try {
      await _db.insert('expenses', e.toMap());
      debugPrint("Insertion réussie");
      await refreshExpenses();
    } catch (e) {
      debugPrint("Erreur insertion: $e");
    }
  }

  Future<void> deleteExpense(int id) async {
    // 1. Mise à jour immédiate de la liste en mémoire (pour Flutter)
    _expenses.removeWhere((item) => item.id == id);
    notifyListeners(); // On prévient l'interface TOUT DE SUITE

    // 2. Ensuite, on fait le ménage en arrière-plan
    if (kIsWeb) {
      // Sur Chrome, on s'arrête là car on n'a pas de DB
      return;
    }

    try {
      // Suppression réelle dans la base de données
      await _db.delete('expenses', where: 'id = ?', whereArgs: [id]);
      // Pas besoin de refreshExpenses() ici car on a déjà géré la liste locale
    } catch (e) {
      print("Erreur suppression: $e");
      // Optionnel : si ça échoue, on peut recharger la liste pour être sûr
      await refreshExpenses();
    }
  }

  // Paramètres
  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('dark') ?? false;
    _currency = prefs.getString('cur') ?? '€';
    notifyListeners();
  }

  void toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark', _isDarkMode);
    notifyListeners();
  }

  void setCurrency(String cur) async {
    _currency = cur;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cur', cur);
    notifyListeners();
  }
}
