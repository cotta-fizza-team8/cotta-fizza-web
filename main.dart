import 'package:flutter/material.dart';
import 'screens/main_layout.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CottaPizzaApp());
}

class CottaPizzaApp extends StatelessWidget {
  const CottaPizzaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cotta Pizza Web',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF14161B),
        primaryColor: const Color(0xFFFF8C24),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF8C24),
          secondary: Color(0xFFFF8C24),
        ),
      ),
      home: const MainLayout(),
    );
  }
}