import 'package:flutter/material.dart';
import 'home/home_page.dart';
void main() {
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Мои задачи',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7FAFD),
        colorSchemeSeed: const Color(0xFF168FE5),
      ),
      home: const HomePage(),
    );
  }
}
