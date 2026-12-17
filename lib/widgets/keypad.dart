import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weight/screens/home_screen.dart' as weight_app;

import '../providers/provider.dart';
import '../screens/daily.dart';
import '../screens/gross.dart';
import '../screens/input.dart';
import '../screens/record.dart';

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

class Keypad extends StatelessWidget {
  final double? rowHeight;

  const Keypad({super.key, this.rowHeight});

  Widget button(
    BuildContext context,
    String text,
    double scale, {
    Color? color,
    Color textColor = Colors.white,
    IconData? icon,
  }) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.all(2.5 * scale),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? const Color(0xff37474F),
            foregroundColor: textColor,
            elevation: 3,
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10 * scale),
            ),
          ),
          onPressed: () async {
            final provider = context.read<ProductionProvider>();

            if (text == "0" ||
                text == "00" ||
                text == "000" ||
                int.tryParse(text) != null) {
              provider.addNumber(text);
            } else if (text == "X") {
              provider.deleteOne();
            } else if (text == "C") {
              provider.clearCurrent();
            } else if (text == "✔") {
              await provider.nextField();
            } else if (text == "W") {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Theme(
                    data: _weightTheme,
                    child: const weight_app.HomeScreen(),
                  ),
                ),
              );
            } else if (text == "G") {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GrossScreen()),
              );
            } else if (text == "I") {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InputSheet()),
              );
            } else if (text == "D") {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DailyReport()),
              );
            } else if (text == "R") {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RecordScreen()),
              );
            }
          },
          child: LayoutBuilder(
            builder: (context, btnConstraints) {
              double h = btnConstraints.maxHeight;
              double iconSize = (h * 0.45).clamp(16.0, 30.0);
              double fontSize = (h * 0.40).clamp(14.0, 24.0);

              return FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: EdgeInsets.all(2 * scale),
                  child: icon != null
                      ? Icon(icon, size: iconSize, color: Colors.white)
                      : Text(
                          text,
                          style: TextStyle(
                            fontSize: fontSize,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget row(BuildContext context, List<Widget> buttons, double scale) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: buttons,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double availableWidth = constraints.maxWidth;
        double availableHeight = constraints.maxHeight;
        double scale = (availableWidth / 375).clamp(0.65, 1.3);

        double vPadding = (availableHeight * 0.015).clamp(2.0, 8.0);
        double hPadding = (availableWidth * 0.015).clamp(2.0, 8.0);

        return Container(
          padding:
              EdgeInsets.symmetric(horizontal: hPadding, vertical: vPadding),
          margin:
              EdgeInsets.symmetric(horizontal: hPadding, vertical: 2 * scale),
          decoration: BoxDecoration(
            color: const Color(0xff263238),
            borderRadius: BorderRadius.circular(16 * scale),
            boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black26)],
          ),
          child: Column(
            children: [
              // Row 1: Actions Bar (W, Clear, Backspace, Submit)
              row(
                  context,
                  [
                    button(
                      context,
                      "W",
                      scale,
                      color: Colors.blue.shade900,
                    ),
                    button(
                      context,
                      "C",
                      scale,
                      color: Colors.orange.shade700,
                      icon: Icons.clear,
                    ),
                    button(
                      context,
                      "X",
                      scale,
                      color: Colors.orange.shade700,
                      icon: Icons.backspace,
                    ),
                    button(
                      context,
                      "✔",
                      scale,
                      color: Colors.green.shade800,
                      icon: Icons.check_circle,
                    ),
                  ],
                  scale),
              // Row 2: 7, 8, 9 & Input Sheet
              row(
                  context,
                  [
                    button(context, "7", scale),
                    button(context, "8", scale),
                    button(context, "9", scale),
                    button(context, "I", scale, color: Colors.blue.shade700),
                  ],
                  scale),
              // Row 3: 4, 5, 6 & Gross Screen
              row(
                  context,
                  [
                    button(context, "4", scale),
                    button(context, "5", scale),
                    button(context, "6", scale),
                    button(context, "G", scale, color: Colors.green.shade700),
                  ],
                  scale),
              // Row 4: 1, 2, 3 & Record Screen
              row(
                  context,
                  [
                    button(context, "1", scale),
                    button(context, "2", scale),
                    button(context, "3", scale),
                    button(context, "R", scale, color: Colors.purple.shade700),
                  ],
                  scale),
              // Row 5: 0, 00, 000 & Daily Report
              row(
                  context,
                  [
                    button(context, "0", scale),
                    button(context, "00", scale),
                    button(context, "000", scale),
                    button(context, "D", scale, color: Colors.teal.shade700),
                  ],
                  scale),
            ],
          ),
        );
      },
    );
  }
}
