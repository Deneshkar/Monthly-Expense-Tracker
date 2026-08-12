class Loan {
  final int? id;
  final int? userId;
  final String name;
  final double amount;
  final DateTime date;
  final String? reason;
  final String type; // 'borrowed' or 'lent'
  final bool isRepaid;

  Loan({
    this.id,
    this.userId,
    required this.name,
    required this.amount,
    required this.date,
    this.reason,
    required this.type,
    this.isRepaid = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'amount': amount,
      'date': date.toIso8601String(),
      'reason': reason,
      'type': type,
      'isRepaid': isRepaid ? 1 : 0,
    };
  }

  factory Loan.fromMap(Map<String, dynamic> map) {
    return Loan(
      id: map['id'],
      userId: map['userId'],
      name: map['name'],
      amount: map['amount'],
      date: DateTime.parse(map['date']),
      reason: map['reason'],
      type: map['type'],
      isRepaid: map['isRepaid'] == 1,
    );
  }

  Loan copyWith({
    int? id,
    int? userId,
    String? name,
    double? amount,
    DateTime? date,
    String? reason,
    String? type,
    bool? isRepaid,
  }) {
    return Loan(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      reason: reason ?? this.reason,
      type: type ?? this.type,
      isRepaid: isRepaid ?? this.isRepaid,
    );
  }
}
