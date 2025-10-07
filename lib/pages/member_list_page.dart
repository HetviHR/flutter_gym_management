import 'package:flutter/material.dart';
import '../data/db_helper.dart';
import '../models/member.dart';
import 'member_form_page.dart';
import 'member_detail_page.dart';

class MemberListPage extends StatefulWidget {
  const MemberListPage({super.key});

  @override
  State<MemberListPage> createState() => _MemberListPageState();
}

class _MemberListPageState extends State<MemberListPage> {
  final db = DBHelper.instance;
  List<Member> members = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future _load() async {
    members = await db.getAllMembers();
    setState(() {});
  }

  void _delete(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete member'),
        content: const Text('Are you sure you want to delete this member?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await db.deleteMember(id);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = MediaQuery.of(context).size.width > 600 ? 24.0 : 12.0;
    return Scaffold(
      appBar: AppBar(title: const Text('Gym Members')),
      body: Padding(
        padding: EdgeInsets.all(spacing),
        child: ListView.builder(
          itemCount: members.length,
          itemBuilder: (context, i) {
            final m = members[i];
            return Card(
              elevation: 2,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  child: Text(
                    m.name.isNotEmpty
                        ? m.name.trim().split(' ').map((s) => s[0]).take(2).join()
                        : '?',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(spacing: 8, runSpacing: 4, children: [
                      Chip(label: Text(m.plan)),
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.email, size: 14),
                        const SizedBox(width: 4),
                        Text(m.email),
                      ]),
                    ]),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.phone, size: 14),
                      const SizedBox(width: 6),
                      Text(m.phone),
                      const SizedBox(width: 12),
                      const Icon(Icons.calendar_today, size: 14),
                      const SizedBox(width: 6),
                      Text(m.startDate.toLocal().toString().split(' ').first),
                    ]),
                  ],
                ),
                isThreeLine: true,
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MemberDetailPage(memberId: m.id!),
                    ),
                  );
                  _load();
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, color: Theme.of(context).colorScheme.primary),
                      onPressed: () async {
                        final saved = await Navigator.of(context).push<bool?>(
                          MaterialPageRoute(
                            builder: (_) => MemberFormPage(member: m),
                          ),
                        );
                        if (saved == true) _load();
                      },
                    ),
                    IconButton(icon: Icon(Icons.delete, color: Colors.red.shade400), onPressed: () => _delete(m.id!)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final saved = await Navigator.of(context).push<bool?>(
            MaterialPageRoute(builder: (_) => const MemberFormPage()),
          );
          if (saved == true) _load();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
