import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WeightCalculatorApp());
}

class WeightCalculatorApp extends StatelessWidget {
  const WeightCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weight Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0E17),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF06B6D4),
          surface: Color(0xFF131B2E),
          surfaceContainer: Color(0xFF182238),
          onSurface: Colors.white,
        ),
        textTheme: ThemeData.dark().textTheme,
      ),
      home: const HomeScreen(),
    );
  }
}
