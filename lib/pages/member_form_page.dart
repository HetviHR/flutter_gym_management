import 'package:flutter/material.dart';
import '../models/member.dart';
import '../data/db_helper.dart';

class MemberFormPage extends StatefulWidget {
  final Member? member;
  const MemberFormPage({super.key, this.member});

  @override
  State<MemberFormPage> createState() => _MemberFormPageState();
}

class _MemberFormPageState extends State<MemberFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _plan = TextEditingController();
  String? _planValue;
  DateTime _startDate = DateTime.now();

  final db = DBHelper.instance;

  @override
  void initState() {
    super.initState();
    if (widget.member != null) {
      _name.text = widget.member!.name;
      _email.text = widget.member!.email;
      _phone.text = widget.member!.phone;
      _plan.text = widget.member!.plan;
      _planValue = widget.member!.plan;
      _startDate = widget.member!.startDate;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _plan.dispose();
    super.dispose();
  }

  Future _save() async {
    if (!_formKey.currentState!.validate()) return;
    final member = Member(
      id: widget.member?.id,
      name: _name.text,
      email: _email.text,
      phone: _phone.text,
      plan: _plan.text,
      startDate: _startDate,
    );
    if (widget.member == null) {
      await db.insertMember(member);
    } else {
      await db.updateMember(member);
    }
    if (!mounted) return;
    // show confirmation
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Member saved')));
    // pop and indicate success so caller can refresh
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.member != null;
    final wide = MediaQuery.of(context).size.width > 600;
    final pad = EdgeInsets.symmetric(horizontal: wide ? 80 : 16, vertical: 16);
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Member' : 'New Member')),
      body: Padding(
        padding: pad,
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: ListView(
                shrinkWrap: true,
                children: [
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter name' : null,
                  ),
                  TextFormField(
                    controller: _email,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter email' : null,
                  ),
                  TextFormField(
                    controller: _phone,
                    decoration: const InputDecoration(labelText: 'Phone'),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter phone' : null,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _planValue,
                    decoration: const InputDecoration(labelText: 'Plan'),
                    items: const [
                      DropdownMenuItem(value: 'Weekly', child: Text('Weekly')),
                      DropdownMenuItem(
                        value: 'Monthly',
                        child: Text('Monthly'),
                      ),
                      DropdownMenuItem(value: 'Yearly', child: Text('Yearly')),
                      DropdownMenuItem(
                        value: '5 Yearly',
                        child: Text('5 Yearly'),
                      ),
                    ],
                    onChanged: (v) {
                      setState(() {
                        _planValue = v;
                        _plan.text = v ?? '';
                      });
                    },
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Select plan' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Start: ${_startDate.toLocal().toString().split(' ').first}',
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: _startDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (d != null) setState(() => _startDate = d);
                        },
                        child: const Text('Pick'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _save,
                          child: const Text('Save'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
