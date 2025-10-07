import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
// web storage implementation
import 'db_web_storage.dart' as webstore;
import '../models/member.dart';
import '../models/fee.dart';
import '../models/attendance.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();

  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gym.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
CREATE TABLE members (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT NOT NULL,
  plan TEXT NOT NULL,
  startDate TEXT NOT NULL
)
''');

    await db.execute('''
CREATE TABLE fees (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  memberId INTEGER NOT NULL,
  amount REAL NOT NULL,
  status TEXT NOT NULL,
  dueDate TEXT NOT NULL,
  paidAt TEXT,
  FOREIGN KEY(memberId) REFERENCES members(id) ON DELETE CASCADE
)
''');

    await db.execute('''
CREATE TABLE attendance (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  memberId INTEGER NOT NULL,
  date TEXT NOT NULL,
  present INTEGER NOT NULL,
  FOREIGN KEY(memberId) REFERENCES members(id) ON DELETE CASCADE
)
''');
  }

  // Members CRUD
  Future<int> insertMember(Member m) async {
    if (kIsWeb) {
      return await webstore.insertMemberWeb(m.toMap());
    }
    final db = await instance.database;
    return await db.insert('members', m.toMap());
  }

  Future<List<Member>> getAllMembers() async {
    if (kIsWeb) {
      final list = await webstore.getAllMembersWeb();
      return list.map((e) => Member.fromMap(e)).toList();
    }
    final db = await instance.database;
    final result = await db.query('members', orderBy: 'name');
    return result.map((e) => Member.fromMap(e)).toList();
  }

  Future<Member?> getMemberById(int id) async {
    if (kIsWeb) {
      final m = await webstore.getMemberByIdWeb(id);
      return m == null ? null : Member.fromMap(m);
    }
    final db = await instance.database;
    final res = await db.query('members', where: 'id = ?', whereArgs: [id]);
    if (res.isNotEmpty) return Member.fromMap(res.first);
    return null;
  }

  Future<int> updateMember(Member m) async {
    if (kIsWeb) {
      return await webstore.updateMemberWeb(m.toMap());
    }
    final db = await instance.database;
    return db.update('members', m.toMap(), where: 'id = ?', whereArgs: [m.id]);
  }

  Future<int> deleteMember(int id) async {
    if (kIsWeb) {
      return await webstore.deleteMemberWeb(id);
    }
    final db = await instance.database;
    return db.delete('members', where: 'id = ?', whereArgs: [id]);
  }

  // Fees CRUD
  Future<int> insertFee(Fee f) async {
    if (kIsWeb) return await webstore.insertFeeWeb(f.toMap());
    final db = await instance.database;
    return await db.insert('fees', f.toMap());
  }

  Future<List<Fee>> getFeesForMember(int memberId) async {
    if (kIsWeb) {
      final list = await webstore.getFeesForMemberWeb(memberId);
      return list.map((e) => Fee.fromMap(e)).toList();
    }
    final db = await instance.database;
    final res = await db.query(
      'fees',
      where: 'memberId = ?',
      whereArgs: [memberId],
    );
    return res.map((e) => Fee.fromMap(e)).toList();
  }

  Future<int> updateFee(Fee f) async {
    if (kIsWeb) return await webstore.updateFeeWeb(f.toMap());
    final db = await instance.database;
    return db.update('fees', f.toMap(), where: 'id = ?', whereArgs: [f.id]);
  }

  Future<int> deleteFee(int id) async {
    if (kIsWeb) return await webstore.deleteFeeWeb(id);
    final db = await instance.database;
    return db.delete('fees', where: 'id = ?', whereArgs: [id]);
  }

  // Attendance CRUD
  Future<int> insertAttendance(Attendance a) async {
    if (kIsWeb) return await webstore.insertAttendanceWeb(a.toMap());
    final db = await instance.database;
    return db.insert('attendance', a.toMap());
  }

  Future<Attendance?> getAttendanceForMemberOn(
    int memberId,
    DateTime date,
  ) async {
    final d = DateTime(date.year, date.month, date.day).toIso8601String();
    if (kIsWeb) {
      final m = await webstore.getAttendanceForMemberOnWeb(memberId, d);
      return m == null ? null : Attendance.fromMap(m);
    }
    final db = await instance.database;
    final res = await db.query(
      'attendance',
      where: 'memberId = ? AND date = ?',
      whereArgs: [memberId, d],
    );
    if (res.isNotEmpty) return Attendance.fromMap(res.first);
    return null;
  }

  Future<List<Attendance>> getAttendanceForMember(int memberId) async {
    if (kIsWeb) {
      final list = await webstore.getAttendanceForMemberWeb(memberId);
      return list.map((e) => Attendance.fromMap(e)).toList();
    }
    final db = await instance.database;
    final res = await db.query(
      'attendance',
      where: 'memberId = ?',
      whereArgs: [memberId],
      orderBy: 'date DESC',
    );
    return res.map((e) => Attendance.fromMap(e)).toList();
  }

  Future<int> updateAttendance(Attendance a) async {
    if (kIsWeb) return await webstore.updateAttendanceWeb(a.toMap());
    final db = await instance.database;
    return db.update(
      'attendance',
      a.toMap(),
      where: 'id = ?',
      whereArgs: [a.id],
    );
  }

  Future<int> deleteAttendance(int id) async {
    if (kIsWeb) return await webstore.deleteAttendanceWeb(id);
    final db = await instance.database;
    return db.delete('attendance', where: 'id = ?', whereArgs: [id]);
  }

  /// Upsert attendance for member+date (insert if missing, update if exists)
  Future<void> upsertAttendance(
    int memberId,
    DateTime date,
    bool present,
  ) async {
    final existing = await getAttendanceForMemberOn(memberId, date);
    final a = Attendance(
      memberId: memberId,
      date: DateTime(date.year, date.month, date.day),
      present: present,
    );
    if (existing == null) {
      await insertAttendance(a);
    } else {
      final updated = Attendance(
        id: existing.id,
        memberId: memberId,
        date: a.date,
        present: present,
      );
      await updateAttendance(updated);
    }
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
