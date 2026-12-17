import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/provider.dart';

class TotalsDisplay extends StatelessWidget {
  const TotalsDisplay({super.key});

  Widget _buildTotalBox({
    required BuildContext context,
    required int value,
    required Color color,
    required double scale,
  }) {
    return Expanded(
      child: Container(
        margin:
            EdgeInsets.symmetric(horizontal: 3.5 * scale, vertical: 2 * scale),
        padding:
            EdgeInsets.symmetric(vertical: 6 * scale, horizontal: 8 * scale),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10 * scale),
          border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
          boxShadow: [
            BoxShadow(
              blurRadius: 3,
              color: color.withValues(alpha: 0.1),
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value.toString(),
              style: TextStyle(
                fontSize: 22 * scale,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProductionProvider>();
    double screenWidth = MediaQuery.of(context).size.width;
    double scale = (screenWidth / 375).clamp(0.7, 1.3);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 6 * scale, vertical: 2 * scale),
      child: Row(
        children: [
          _buildTotalBox(
            context: context,
            value: p.currentTotal,
            color: Colors.indigo.shade700,
            scale: scale,
          ),
          _buildTotalBox(
            context: context,
            value: p.previousTotal,
            color: Colors.teal.shade700,
            scale: scale,
          ),
        ],
      ),
    );
  }
}
