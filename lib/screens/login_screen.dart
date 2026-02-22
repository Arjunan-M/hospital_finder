import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'register_screen.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen>{
  final _emailCtl = TextEditingController();
  final _passCtl = TextEditingController();
  bool _loading = false;
  String? _error;
  @override
  Widget build(BuildContext context){
    final auth = Provider.of<AuthService>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          TextField(controller: _emailCtl, decoration: const InputDecoration(labelText: 'Email')),
          TextField(controller: _passCtl, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
          const SizedBox(height: 12),
          if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
          ElevatedButton(
            onPressed: _loading ? null : () async {
              setState(()=>_loading=true);
              try {
                await auth.signIn(_emailCtl.text.trim(), _passCtl.text.trim());
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
              } catch (e) {
                setState(()=>_error=e.toString());
              }
              setState(()=>_loading=false);
            },
            child: _loading ? const CircularProgressIndicator() : const Text('Login'),
          ),
          TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())), child: const Text('Register'))
        ]),
      ),
    );
  }
}
