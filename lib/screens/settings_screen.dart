import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../models/user_profile.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameCtl = TextEditingController();
  final _dobCtl = TextEditingController();
  final _ageCtl = TextEditingController();
  final _bpCtl = TextEditingController();
  final _sugarCtl = TextEditingController();
  final _conditionsCtl = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final fs = Provider.of<FirestoreService>(context, listen: false);
    final profile = await fs.getUserProfile(uid);
    if (profile != null) {
      _nameCtl.text = profile.name;
      _dobCtl.text = profile.dob.toIso8601String().split('T').first;
      _ageCtl.text = profile.age.toString();
      _bpCtl.text = profile.bp.toString();
      _sugarCtl.text = profile.sugar.toString();
      _conditionsCtl.text = profile.conditions.join(', ');
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final fs = Provider.of<FirestoreService>(context, listen: false);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: _loading ? const Center(child: CircularProgressIndicator()) : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          TextField(controller: _nameCtl, decoration: const InputDecoration(labelText: 'Name')),
          TextField(controller: _dobCtl, decoration: const InputDecoration(labelText: 'DOB (yyyy-mm-dd)')),
          TextField(controller: _ageCtl, decoration: const InputDecoration(labelText: 'Age')),
          TextField(controller: _bpCtl, decoration: const InputDecoration(labelText: 'BP')),
          TextField(controller: _sugarCtl, decoration: const InputDecoration(labelText: 'Sugar')),
          TextField(controller: _conditionsCtl, decoration: const InputDecoration(labelText: 'Conditions (comma separated)')),
          const SizedBox(height:12),
          ElevatedButton(onPressed: () async {
            if (uid == null) return;
            final dob = DateTime.parse(_dobCtl.text.trim());
            final profile = UserProfile(
              uid: uid,
              name: _nameCtl.text.trim(),
              dob: dob,
              age: int.tryParse(_ageCtl.text.trim()) ?? 0,
              bp: double.tryParse(_bpCtl.text.trim()) ?? 0,
              sugar: double.tryParse(_sugarCtl.text.trim()) ?? 0,
              conditions: _conditionsCtl.text.split(',').map((s)=>s.trim()).where((s)=>s.isNotEmpty).toList(),
            );
            await fs.saveUserProfile(profile);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
          }, child: const Text('Save')),
        ]),
      ),
    );
  }
}
