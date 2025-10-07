// Web storage implementation using shared_preferences so it works on web and mobile.
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

Future<List<Map<String, dynamic>>> _loadList(String key) async {
  final sp = await SharedPreferences.getInstance();
  final raw = sp.getString(key);
  if (raw == null) return [];
  final list = jsonDecode(raw) as List<dynamic>;
  return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
}

Future<void> _saveList(String key, List<Map<String, dynamic>> list) async {
  final sp = await SharedPreferences.getInstance();
  await sp.setString(key, jsonEncode(list));
}

// Members
Future<int> insertMemberWeb(Map<String, dynamic> m) async {
  final list = await _loadList('members');
  final id =
      (list
          .map((e) => e['id'] as int? ?? 0)
          .fold<int>(0, (p, e) => e > p ? e : p)) +
      1;
  m['id'] = id;
  list.add(m);
  await _saveList('members', list);
  return id;
}

Future<List<Map<String, dynamic>>> getAllMembersWeb() async {
  return await _loadList('members');
}

Future<Map<String, dynamic>?> getMemberByIdWeb(int id) async {
  final list = await _loadList('members');
  try {
    return list.cast<Map<String, dynamic>>().firstWhere(
      (e) => (e['id'] as int?) == id,
    );
  } catch (_) {
    return null;
  }
}

Future<int> updateMemberWeb(Map<String, dynamic> m) async {
  final list = await _loadList('members');
  final idx = list.indexWhere((e) => (e['id'] as int?) == (m['id'] as int?));
  if (idx == -1) return 0;
  list[idx] = m;
  await _saveList('members', list);
  return 1;
}

Future<int> deleteMemberWeb(int id) async {
  final list = await _loadList('members');
  list.removeWhere((e) => (e['id'] as int?) == id);
  await _saveList('members', list);
  // Also delete related fees and attendance
  final fees = await _loadList('fees');
  fees.removeWhere((f) => (f['memberId'] as int?) == id);
  await _saveList('fees', fees);
  final at = await _loadList('attendance');
  at.removeWhere((a) => (a['memberId'] as int?) == id);
  await _saveList('attendance', at);
  return 1;
}

// Fees
Future<int> insertFeeWeb(Map<String, dynamic> f) async {
  final list = await _loadList('fees');
  final id =
      (list
          .map((e) => e['id'] as int? ?? 0)
          .fold<int>(0, (p, e) => e > p ? e : p)) +
      1;
  f['id'] = id;
  list.add(f);
  await _saveList('fees', list);
  return id;
}

Future<List<Map<String, dynamic>>> getFeesForMemberWeb(int memberId) async {
  final list = await _loadList('fees');
  return list.where((e) => (e['memberId'] as int?) == memberId).toList();
}

Future<int> updateFeeWeb(Map<String, dynamic> f) async {
  final list = await _loadList('fees');
  final idx = list.indexWhere((e) => (e['id'] as int?) == (f['id'] as int?));
  if (idx == -1) return 0;
  list[idx] = f;
  await _saveList('fees', list);
  return 1;
}

Future<int> deleteFeeWeb(int id) async {
  final list = await _loadList('fees');
  list.removeWhere((e) => (e['id'] as int?) == id);
  await _saveList('fees', list);
  return 1;
}

// Attendance
Future<int> insertAttendanceWeb(Map<String, dynamic> a) async {
  final list = await _loadList('attendance');
  final id =
      (list
          .map((e) => e['id'] as int? ?? 0)
          .fold<int>(0, (p, e) => e > p ? e : p)) +
      1;
  a['id'] = id;
  list.add(a);
  await _saveList('attendance', list);
  return id;
}

Future<Map<String, dynamic>?> getAttendanceForMemberOnWeb(
  int memberId,
  String dateIso,
) async {
  final list = await _loadList('attendance');
  try {
    return list.cast<Map<String, dynamic>>().firstWhere(
      (e) =>
          (e['memberId'] as int?) == memberId &&
          (e['date'] as String) == dateIso,
    );
  } catch (_) {
    return null;
  }
}

Future<List<Map<String, dynamic>>> getAttendanceForMemberWeb(
  int memberId,
) async {
  final list = await _loadList('attendance');
  final filtered = list
      .where((e) => (e['memberId'] as int?) == memberId)
      .toList();
  filtered.sort((a, b) => (b['date'] as String).compareTo(a['date'] as String));
  return filtered;
}

Future<int> updateAttendanceWeb(Map<String, dynamic> a) async {
  final list = await _loadList('attendance');
  final idx = list.indexWhere((e) => (e['id'] as int?) == (a['id'] as int?));
  if (idx == -1) return 0;
  list[idx] = a;
  await _saveList('attendance', list);
  return 1;
}

Future<int> deleteAttendanceWeb(int id) async {
  final list = await _loadList('attendance');
  list.removeWhere((e) => (e['id'] as int?) == id);
  await _saveList('attendance', list);
  return 1;
}
