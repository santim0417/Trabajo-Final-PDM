import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const ApiMonedasApp());
}

class ApiMonedasApp extends StatelessWidget {
  const ApiMonedasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Consulta de Cambios de Moneda',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
