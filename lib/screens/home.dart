import 'package:flutter/material.dart';

import '../widgets/dropdowns.dart';
import '../widgets/display.dart';
import '../widgets/keypad.dart';
import '../widgets/totals_display.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/logo.png',
              height: 32,
              errorBuilder: (context, error, stackTrace) => const SizedBox(),
            ),
            const SizedBox(width: 8),
            const Text(
              "ET",
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.blueGrey.shade900,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: const SafeArea(
        child: Column(
          children: [
            Dropdowns(),
            Display(),
            TotalsDisplay(),
            Expanded(
              child: Keypad(),
            ),
          ],
        ),
      ),
    );
  }
}
