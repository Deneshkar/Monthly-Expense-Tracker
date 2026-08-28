class Loan {
  final int? id;
  final int? userId;
  final String name;
  final double amount;
  final double paidAmount;
  final DateTime date;
  final String? reason;
  final String type; // 'borrowed' or 'lent'
  final bool isRepaid;

  Loan({
    this.id,
    this.userId,
    required this.name,
    required this.amount,
    this.paidAmount = 0.0,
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
      'paidAmount': paidAmount,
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
      paidAmount: map['paidAmount'] ?? 0.0,
      date: DateTime.parse(map['date']),
      reason: map['reason'],
      type: map['type'],
      isRepaid: map['isRepaid'] == 1,
    );
  }

  double get remaining => amount - paidAmount;

  Loan copyWith({
    int? id,
    int? userId,
    String? name,
    double? amount,
    double? paidAmount,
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
      paidAmount: paidAmount ?? this.paidAmount,
      date: date ?? this.date,
      reason: reason ?? this.reason,
      type: type ?? this.type,
      isRepaid: isRepaid ?? this.isRepaid,
    );
  }
}

class LoanAllocation {
  final Loan loan;
  final double allocated;
  final bool fullyRepaid;

  const LoanAllocation({
    required this.loan,
    required this.allocated,
    required this.fullyRepaid,
  });
}
