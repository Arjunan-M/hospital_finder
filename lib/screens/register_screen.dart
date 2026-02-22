import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/user_profile.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}
class _RegisterScreenState extends State<RegisterScreen>{
  final _emailCtl = TextEditingController();
  final _passCtl = TextEditingController();
  final _nameCtl = TextEditingController();
  final _dobCtl = TextEditingController();
  final _ageCtl = TextEditingController();
  final _bpCtl = TextEditingController();
  final _sugarCtl = TextEditingController();
  final _conditionsCtl = TextEditingController();
  bool _loading=false; String? _error;

  @override
  Widget build(BuildContext context){
    final auth = Provider.of<AuthService>(context, listen:false);
    final fs = Provider.of<FirestoreService>(context, listen:false);
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          TextField(controller: _emailCtl, decoration: const InputDecoration(labelText:'Email')),
          TextField(controller: _passCtl, decoration: const InputDecoration(labelText:'Password'), obscureText: true),
          TextField(controller: _nameCtl, decoration: const InputDecoration(labelText:'Full name')),
          TextField(controller: _dobCtl, decoration: const InputDecoration(labelText:'DOB (yyyy-mm-dd)')),
          TextField(controller: _ageCtl, decoration: const InputDecoration(labelText:'Age'), keyboardType: TextInputType.number),
          TextField(controller: _bpCtl, decoration: const InputDecoration(labelText:'BP'), keyboardType: TextInputType.number),
          TextField(controller: _sugarCtl, decoration: const InputDecoration(labelText:'Sugar'), keyboardType: TextInputType.number),
          TextField(controller: _conditionsCtl, decoration: const InputDecoration(labelText:'Conditions (comma separated)')),
          const SizedBox(height:12),
          if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
          ElevatedButton(onPressed: _loading?null:() async {
            setState(()=>_loading=true);
            try {
              final cred = await auth.registerWithEmail(_emailCtl.text.trim(), _passCtl.text.trim());
              final uid = cred.user!.uid;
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
              Navigator.pop(context);
            } catch (e) {
              setState(()=>_error=e.toString());
            }
            setState(()=>_loading=false);
          }, child: _loading? const CircularProgressIndicator(): const Text('Create account'))
        ]),
      ),
    );
  }
}
