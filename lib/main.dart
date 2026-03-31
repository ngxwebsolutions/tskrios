import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const TaskerApp());
}

class TaskerApp extends StatelessWidget {
  const TaskerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tasker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF6B21A8),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
