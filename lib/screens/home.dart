import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:weight/screens/home_screen.dart' as weight_app;

import '../providers/provider.dart';
import '../widgets/display.dart';
import '../widgets/dropdowns.dart';
import '../widgets/keypad.dart';
import '../widgets/totals_display.dart';
import 'daily.dart';
import 'gross.dart';
import 'input.dart';
import 'record.dart';
import 'settings/settings_main_screen.dart';

final ThemeData _weightTheme = ThemeData(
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
);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleHardwareKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleHardwareKey);
    super.dispose();
  }

  Future<void> _openWeightApp() async {
    if (_isNavigating) return;
    _isNavigating = true;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Theme(
          data: _weightTheme,
          child: const weight_app.HomeScreen(),
        ),
      ),
    );

    if (mounted) {
      _isNavigating = false;
    }
  }

  bool _handleHardwareKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;

    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return false;

    final provider = context.read<ProductionProvider>();

    if (event.logicalKey == LogicalKeyboardKey.keyW) {
      _openWeightApp();
      return true;
    } else if (event.logicalKey == LogicalKeyboardKey.keyI) {
      Navigator.push(
          context, MaterialPageRoute(builder: (_) => const InputSheet()));
      return true;
    } else if (event.logicalKey == LogicalKeyboardKey.keyG) {
      Navigator.push(
          context, MaterialPageRoute(builder: (_) => const GrossScreen()));
      return true;
    } else if (event.logicalKey == LogicalKeyboardKey.keyR) {
      Navigator.push(
          context, MaterialPageRoute(builder: (_) => const RecordScreen()));
      return true;
    } else if (event.logicalKey == LogicalKeyboardKey.keyD) {
      Navigator.push(
          context, MaterialPageRoute(builder: (_) => const DailyReport()));
      return true;
    } else if (event.logicalKey == LogicalKeyboardKey.digit0 ||
        event.logicalKey == LogicalKeyboardKey.numpad0) {
      provider.addNumber("0");
    } else if (event.logicalKey == LogicalKeyboardKey.digit1 ||
        event.logicalKey == LogicalKeyboardKey.numpad1) {
      provider.addNumber("1");
    } else if (event.logicalKey == LogicalKeyboardKey.digit2 ||
        event.logicalKey == LogicalKeyboardKey.numpad2) {
      provider.addNumber("2");
    } else if (event.logicalKey == LogicalKeyboardKey.digit3 ||
        event.logicalKey == LogicalKeyboardKey.numpad3) {
      provider.addNumber("3");
    } else if (event.logicalKey == LogicalKeyboardKey.digit4 ||
        event.logicalKey == LogicalKeyboardKey.numpad4) {
      provider.addNumber("4");
    } else if (event.logicalKey == LogicalKeyboardKey.digit5 ||
        event.logicalKey == LogicalKeyboardKey.numpad5) {
      provider.addNumber("5");
    } else if (event.logicalKey == LogicalKeyboardKey.digit6 ||
        event.logicalKey == LogicalKeyboardKey.numpad6) {
      provider.addNumber("6");
    } else if (event.logicalKey == LogicalKeyboardKey.digit7 ||
        event.logicalKey == LogicalKeyboardKey.numpad7) {
      provider.addNumber("7");
    } else if (event.logicalKey == LogicalKeyboardKey.digit8 ||
        event.logicalKey == LogicalKeyboardKey.numpad8) {
      provider.addNumber("8");
    } else if (event.logicalKey == LogicalKeyboardKey.digit9 ||
        event.logicalKey == LogicalKeyboardKey.numpad9) {
      provider.addNumber("9");
    } else if (event.logicalKey == LogicalKeyboardKey.backspace ||
        event.logicalKey == LogicalKeyboardKey.delete) {
      provider.deleteOne();
    } else if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter) {
      provider.nextField();
    } else if (event.logicalKey == LogicalKeyboardKey.keyC) {
      provider.clearCurrent();
    } else if (event.logicalKey == LogicalKeyboardKey.escape) {
      provider.clearAll();
    }

    return false;
  }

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
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: "Settings",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsMainScreen(),
                ),
              );
            },
          ),
        ],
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
