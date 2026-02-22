import 'dart:async';
import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}
class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState(){
    super.initState();
    Timer(const Duration(seconds: 1), _redirect);
  }
  void _redirect(){
    final auth = Provider.of<AuthService>(context, listen: false);
    if (auth.currentUser == null) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    }
  }
  @override
  Widget build(BuildContext context){
    return const Scaffold(
      body: Center(child: Text('Hospital Finder', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold))),
    );
  }
}
