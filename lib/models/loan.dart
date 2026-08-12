class Loan {
  final int? id;
  final String name;
  final double amount;
  final DateTime date;
  final String? reason;
  final String type; // 'borrowed' or 'lent'

  Loan({
    this.id,
    required this.name,
    required this.amount,
    required this.date,
    this.reason,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'date': date.toIso8601String(),
      'reason': reason,
      'type': type,
    };
  }

  factory Loan.fromMap(Map<String, dynamic> map) {
    return Loan(
      id: map['id'],
      name: map['name'],
      amount: map['amount'],
      date: DateTime.parse(map['date']),
      reason: map['reason'],
      type: map['type'],
    );
  }

  Loan copyWith({
    int? id,
    String? name,
    double? amount,
    DateTime? date,
    String? reason,
    String? type,
  }) {
    return Loan(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      reason: reason ?? this.reason,
      type: type ?? this.type,
    );
  }
}
