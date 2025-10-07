import 'package:flutter/material.dart';
// no external date formatting package used; use a small helper below
import '../data/db_helper.dart';
import '../models/member.dart';
import '../models/fee.dart';
import '../models/attendance.dart';

class MemberDetailPage extends StatefulWidget {
  final int memberId;
  // optional: open with a specific section in view: 'fees' or 'attendance'
  final String? initialSection;
  const MemberDetailPage({super.key, required this.memberId, this.initialSection});

  @override
  State<MemberDetailPage> createState() => _MemberDetailPageState();
}

class _MemberDetailPageState extends State<MemberDetailPage> {
  final db = DBHelper.instance;
  Member? member;
  List<Fee> fees = [];
  List<Attendance> attendance = [];
  Attendance? todayAttendance;
  final _feesKey = GlobalKey();
  final _attendanceKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _fmt(DateTime d) {
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future _load() async {
    member = await db.getMemberById(widget.memberId);
    fees = await db.getFeesForMember(widget.memberId);
    attendance = await db.getAttendanceForMember(widget.memberId);
    todayAttendance = await db.getAttendanceForMemberOn(
      widget.memberId,
      DateTime.now(),
    );
    setState(() {});
    // after load, if caller requested a section, scroll to it
    if (widget.initialSection != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSection(widget.initialSection!));
    }
  }

  void _scrollToSection(String section) {
    try {
      if (section == 'fees' && _feesKey.currentContext != null) {
        Scrollable.ensureVisible(_feesKey.currentContext!, duration: const Duration(milliseconds: 300));
      } else if (section == 'attendance' && _attendanceKey.currentContext != null) {
        Scrollable.ensureVisible(_attendanceKey.currentContext!, duration: const Duration(milliseconds: 300));
      }
    } catch (_) {}
  }

  Future _addFee() async {
    final amountCtrl = TextEditingController();
    DateTime due = DateTime.now().add(const Duration(days: 30));
    final form = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Fee'),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: amountCtrl,
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? 'Enter' : null,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('Due: ${_fmt(due)}'),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: due,
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (d != null) setState(() => due = d);
                    },
                    child: const Text('Pick'),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!form.currentState!.validate()) return;
              final amt = double.tryParse(amountCtrl.text) ?? 0.0;
              final fee = Fee(
                memberId: widget.memberId,
                amount: amt,
                status: 'due',
                dueDate: due,
              );
              await db.insertFee(fee);
              if (!mounted) return;
              Navigator.pop(context);
              await _load();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future _payFee(Fee f) async {
    final updated = Fee(
      id: f.id,
      memberId: f.memberId,
      amount: f.amount,
      status: 'paid',
      dueDate: f.dueDate,
      paidAt: DateTime.now(),
    );
    await db.updateFee(updated);
    await _load();
  }

  Future _deleteFee(int id) async {
    await db.deleteFee(id);
    await _load();
  }

  Future _toggleTodayAttendance() async {
    final now = DateTime.now();
    final isPresent = todayAttendance?.present ?? false;
    await db.upsertAttendance(widget.memberId, now, !isPresent);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (member == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final wide = MediaQuery.of(context).size.width > 700;
    final pad = EdgeInsets.symmetric(horizontal: wide ? 48 : 12, vertical: 12);
    return Scaffold(
      appBar: AppBar(title: Text(member!.name)),
      body: Padding(
        padding: pad,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary]),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: Text(
                      member!.name.isNotEmpty ? member!.name.split(' ').map((s) => s[0]).take(2).join() : '?',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(member!.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('Plan: ${member!.plan}', style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 2),
                        Text('Start: ${_fmt(member!.startDate)}', style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(onPressed: _addFee, icon: const Icon(Icons.add), label: const Text('Add Fee')),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _scrollToSection('fees'),
                  icon: const Icon(Icons.attach_money),
                  label: const Text('Fees'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => _scrollToSection('attendance'),
                  icon: const Icon(Icons.event_available),
                  label: const Text('Attendance'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Today:'),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: todayAttendance?.present == true
                        ? Colors.red.shade400
                        : Theme.of(context).colorScheme.primary,
                  ),
                  onPressed: _toggleTodayAttendance,
                  child: Text(
                    todayAttendance?.present == true
                        ? 'Mark Absent'
                        : 'Mark Present',
                  ),
                ),
                const SizedBox(width: 12),
                if (todayAttendance != null)
                  Text(
                    'Status: ${todayAttendance!.present ? 'Present' : 'Absent'}',
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(key: _feesKey, child: const Text('Fees', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: fees.length,
                itemBuilder: (context, i) {
                  final f = fees[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      title: Text(
                        '\$${f.amount.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text('Due: ${_fmt(f.dueDate)} • ${f.status}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (f.status != 'paid')
                            IconButton(
                              icon: Icon(
                                Icons.payments,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                              onPressed: () => _payFee(f),
                            ),
                          IconButton(
                            icon: Icon(
                              Icons.delete,
                              color: Colors.red.shade400,
                            ),
                            onPressed: () => _deleteFee(f.id!),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Container(key: _attendanceKey, child: const Text('Attendance History', style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(
              height: 120,
              child: attendance.isEmpty
                  ? const Center(child: Text('No attendance recorded'))
                  : ListView.builder(
                      itemCount: attendance.length,
                      itemBuilder: (context, i) {
                        final a = attendance[i];
                        return ListTile(
                          leading: Icon(
                            a.present
                                ? Icons.check_circle
                                : Icons.remove_circle,
                            color: a.present ? Colors.green : Colors.red,
                          ),
                          title: Text(_fmt(a.date)),
                          subtitle: Text(a.present ? 'Present' : 'Absent'),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
