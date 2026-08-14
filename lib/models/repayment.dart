class Repayment {
  final int? id;
  final int loanId;
  final int? userId;
  final double amount;
  final DateTime date;
  final String? note;

  const Repayment({
    this.id,
    required this.loanId,
    this.userId,
    required this.amount,
    required this.date,
    this.note,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'loanId': loanId,
        'userId': userId,
        'amount': amount,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory Repayment.fromMap(Map<String, dynamic> map) => Repayment(
        id: map['id'],
        loanId: map['loanId'],
        userId: map['userId'],
        amount: map['amount'],
        date: DateTime.parse(map['date']),
        note: map['note'],
      );

  Repayment copyWith({
    int? id,
    int? loanId,
    int? userId,
    double? amount,
    DateTime? date,
    String? note,
  }) =>
      Repayment(
        id: id ?? this.id,
        loanId: loanId ?? this.loanId,
        userId: userId ?? this.userId,
        amount: amount ?? this.amount,
        date: date ?? this.date,
        note: note ?? this.note,
      );
}
