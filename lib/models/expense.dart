class Expense {
  final int? id;
  final int? userId;
  final double amount;
  final String category;
  final String description;
  final DateTime date;
  final DateTime createdAt;
  final bool isIncome;

  Expense({
    this.id,
    this.userId,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
    required this.createdAt,
    this.isIncome = false,
  });

  // Convert an Expense object into a Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'amount': amount,
      'category': category,
      'description': description,
      'date': date.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'isIncome': isIncome ? 1 : 0,
    };
  }

  // Extract an Expense object from a Map (from SQLite)
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      userId: map['userId'],
      amount: map['amount'],
      category: map['category'],
      description: map['description'],
      date: DateTime.parse(map['date']),
      createdAt: DateTime.parse(map['createdAt']),
      isIncome: map['isIncome'] == 1,
    );
  }

  // Create a copy of Expense with modified fields
  Expense copyWith({
    int? id,
    int? userId,
    double? amount,
    String? category,
    String? description,
    DateTime? date,
    DateTime? createdAt,
    bool? isIncome,
  }) {
    return Expense(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      isIncome: isIncome ?? this.isIncome,
    );
  }
}
