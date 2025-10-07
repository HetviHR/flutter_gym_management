class Fee {
  int? id;
  int memberId;
  double amount;
  String status; // paid / due
  DateTime dueDate;
  DateTime? paidAt;

  Fee({
    this.id,
    required this.memberId,
    required this.amount,
    required this.status,
    required this.dueDate,
    this.paidAt,
  });

  factory Fee.fromMap(Map<String, dynamic> m) => Fee(
    id: m['id'] as int?,
    memberId: m['memberId'] as int,
    amount: (m['amount'] as num).toDouble(),
    status: m['status'] as String,
    dueDate: DateTime.parse(m['dueDate'] as String),
    paidAt: (m['paidAt'] as String?) == null || (m['paidAt'] as String).isEmpty
        ? null
        : DateTime.parse(m['paidAt'] as String),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'memberId': memberId,
    'amount': amount,
    'status': status,
    'dueDate': dueDate.toIso8601String(),
    'paidAt': paidAt == null ? null : paidAt!.toIso8601String(),
  };
}
