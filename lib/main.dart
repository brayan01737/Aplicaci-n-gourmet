import 'package:flutter/material.dart';
import 'auth/login_screen.dart';

void main() {
  runApp(const GourmetApp());
}

class GourmetApp extends StatelessWidget {
  const GourmetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gourmet POS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE94560)),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
