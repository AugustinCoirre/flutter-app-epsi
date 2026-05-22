import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_budget/services/app_state.dart';
import 'package:app_budget/pages/add_expense_page.dart';
import 'package:app_budget/pages/settings_page.dart';
import 'package:app_budget/components/expense_tile.dart';

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);

    // Calcul du total pour le header
    double total = state.expenses.fold(0, (sum, item) => sum + item.amount);

    return Scaffold(
      backgroundColor: state.isDarkMode ? Colors.black : Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
            "Mes dépenses",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: state.isDarkMode ? Colors.white : Colors.black87
            )
        ),
        actions: [
          IconButton(
              icon: Icon(Icons.settings_outlined, color: state.isDarkMode ? Colors.white : Colors.black87),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsPage()))
          ),
        ],
      ),
      body: Column(
        children: [
          // --- HEADER : RÉSUMÉ DU BUDGET (VIOLET) ---
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(24),
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: state.isDarkMode
                    ? [Colors.purple[900]!, Colors.deepPurple[900]!]
                    : [Colors.purple[600]!, Colors.deepPurple[400]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                    color: Colors.purple.withOpacity(0.3),
                    blurRadius: 12,
                    offset: Offset(0, 6)
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Total dépensé", style: TextStyle(color: Colors.white70, fontSize: 16)),
                SizedBox(height: 8),
                Text(
                  "${total.toStringAsFixed(2)} ${state.currency}",
                  style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          // --- SECTION TITRE ---
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Dernières transactions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                      "${state.expenses.length} items",
                      style: TextStyle(color: Colors.purple[700], fontWeight: FontWeight.w600, fontSize: 12)
                  ),
                ),
              ],
            ),
          ),

          // --- LISTE DES DÉPENSES ---
          Expanded(
            child: state.expenses.isEmpty
                ? Center(child: Text("Aucune dépense pour le moment", style: TextStyle(color: Colors.grey)))
                : ListView.builder(
              padding: EdgeInsets.only(bottom: 100), // Espace pour le bouton flottant
              itemCount: state.expenses.length,
              itemBuilder: (context, index) {
                final exp = state.expenses[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  child: ExpenseTile(
                    expense: exp,
                    currency: state.currency,
                    onDelete: (id) => state.deleteExpense(id),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // --- BOUTON AJOUTER (ANCIEN STYLE + VIOLET) ---
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purple[600],
        child: Icon(Icons.add, color: Colors.white),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddExpensePage())),
      ),
    );
  }
}