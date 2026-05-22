import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:app_budget/models/expense.dart';

class ExpenseTile extends StatelessWidget {
  final Expense expense;
  final String currency;
  final Function(int) onDelete;

  const ExpenseTile({
    super.key,
    required this.expense,
    required this.currency,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(expense.id.toString()),
      direction: DismissDirection.endToStart,
      confirmDismiss: (dir) async => await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Supprimer cette dépense ?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("Annuler"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                "Supprimer",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
      onDismissed: (direction) {
        onDelete(expense.id!); // Appelle ta fonction deleteExpense
      },
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: ListTile(
        leading: CircleAvatar(child: Icon(_getCategoryIcon(expense.category))),
        title: Text(
          "${expense.amount.toStringAsFixed(2)} $currency",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(expense.category),
        trailing: Text(
          DateFormat('dd/MM/yyyy').format(expense.date),
          style: TextStyle(color: Colors.grey[600]),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String? category) {
    // On gère le cas où la catégorie serait nulle ou vide
    if (category == null || category.isEmpty) return Icons.help_outline;

    switch (category.toLowerCase()) {
      case 'alimentation':
        return Icons.restaurant;
      case 'transport':
        return Icons.directions_car;
      case 'loisirs':
        return Icons.celebration; // Un peu plus "fun" que movie
      case 'santé':
      case 'sante': // On gère les deux écritures
        return Icons.medical_services_outlined;
      case 'loyer':
      case 'logement':
        return Icons.home_work_outlined;
      default:
        return Icons.monetization_on_outlined;
    }
  }
}
