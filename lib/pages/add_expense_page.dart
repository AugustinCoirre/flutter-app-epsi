import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; // N'oublie pas d'ajouter intl dans ton pubspec.yaml

import 'package:app_budget/models/expense.dart';
import 'package:app_budget/services/app_state.dart';

class AddExpensePage extends StatefulWidget {
  @override
  _AddExpensePageState createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  String? _category;
  DateTime? _selectedDate = DateTime.now(); // Par défaut à aujourd'hui

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Veuillez choisir une date"))
        );
        return;
      }

      final amountText = _amountController.text.replaceAll(',', '.');
      final amount = double.tryParse(amountText);

      if (amount == null) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Montant invalide"))
        );
        return;
      }

      final exp = Expense(
        amount: amount,
        category: _category!,
        date: _selectedDate!,
      );

      Provider.of<AppState>(context, listen: false).addExpense(exp);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);

    return Scaffold(
      backgroundColor: state.isDarkMode ? Colors.black : Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false, // Empêche la flèche de retour automatique à gauche
        title: Text(
            "Nouvelle dépense",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: state.isDarkMode ? Colors.white : Colors.black87
            )
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.close, color: state.isDarkMode ? Colors.white : Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
          SizedBox(width: 8), // Petit espace pour ne pas coller au bord
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- CHAMP MONTANT ---
              _buildFieldTitle("Combien ?"),
              TextFormField(
                controller: _amountController,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.purple[700]),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: "0.00",
                  prefixIcon: Icon(Icons.euro, color: Colors.purple[600]),
                  filled: true,
                  fillColor: state.isDarkMode ? Colors.grey[900] : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (v) => (v == null || v.isEmpty) ? "Indiquez un montant" : null,
              ),

              SizedBox(height: 24),

              // --- CHAMP CATÉGORIE ---
              _buildFieldTitle("Catégorie"),
              DropdownButtonFormField<String>(
                dropdownColor: state.isDarkMode ? Colors.grey[900] : Colors.white,
                items: ["Alimentation", "Transport", "Loisirs", "Santé", "Loyer"]
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => _category = v,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.category_outlined, color: Colors.purple[600]),
                  filled: true,
                  fillColor: state.isDarkMode ? Colors.grey[900] : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (v) => v == null ? "Sélectionnez une catégorie" : null,
              ),

              SizedBox(height: 24),

              // --- CHAMP DATE ---
              _buildFieldTitle("Date"),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate ?? DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _selectedDate = picked);
                },
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: state.isDarkMode ? Colors.grey[900] : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_month_outlined, color: Colors.purple[600]),
                      SizedBox(width: 12),
                      Text(
                        _selectedDate == null
                            ? "Choisir une date"
                            : DateFormat('dd MMMM yyyy').format(_selectedDate!),
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 48),

              // --- BOUTON ENREGISTRER ---
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple[600],
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 4,
                  shadowColor: Colors.purple.withValues(alpha: 0.4),
                ),
                child: Text("Enregistrer la dépense",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[600]),
      ),
    );
  }
}