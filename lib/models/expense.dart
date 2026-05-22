class Expense {
  final int? id;
  final double amount; // Le montant
  final String category; // La catégorie (ex: alimentation, transport)
  final DateTime date; // La date

  Expense({
    this.id,
    required this.amount,
    required this.category,
    required this.date,
  });

  // Pour la base de données
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      amount: (map['amount'] as num).toDouble(), // Correction ici
      category: map['category'],
      date: DateTime.parse(map['date']),
    );
  }
}