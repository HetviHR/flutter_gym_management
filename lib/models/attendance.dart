class Attendance {
  int? id;
  int memberId;
  DateTime date;
  bool present;

  Attendance({
    this.id,
    required this.memberId,
    required this.date,
    required this.present,
  });

  factory Attendance.fromMap(Map<String, dynamic> m) => Attendance(
    id: m['id'] as int?,
    memberId: m['memberId'] as int,
    date: DateTime.parse(m['date'] as String),
    present: (m['present'] as int) == 1,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'memberId': memberId,
    'date': date.toIso8601String(),
    'present': present ? 1 : 0,
  };
}
