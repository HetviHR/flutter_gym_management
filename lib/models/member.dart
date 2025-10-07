class Member {
  int? id;
  String name;
  String email;
  String phone;
  String plan;
  DateTime startDate;

  Member({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.plan,
    required this.startDate,
  });

  factory Member.fromMap(Map<String, dynamic> m) => Member(
    id: m['id'] as int?,
    name: m['name'] as String,
    email: m['email'] as String,
    phone: m['phone'] as String,
    plan: m['plan'] as String,
    startDate: DateTime.parse(m['startDate'] as String),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'plan': plan,
    'startDate': startDate.toIso8601String(),
  };
}
