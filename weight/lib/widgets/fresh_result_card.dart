import 'package:flutter/material.dart';
import 'package:weight/models/fresh_bin_output.dart';

class FreshResultCard extends StatelessWidget {
  final FreshBinOutput? output;

  const FreshResultCard({
    super.key,
    required this.output,
  });

  String _formatNum(double? val) {
    if (val == null) return '--';
    if (val % 1 == 0) {
      return val.toInt().toString();
    }
    return val.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: const Color(0xFF131B2E),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: const Color(0xFFD97706), width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33D97706),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Row 1: Total Tested & Total Good
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Total Tested',
                  value: _formatNum(output?.totalTested),
                  valueColor: Colors.amberAccent,
                  isFullWidth: true,
                  subtitle: '(Good + Rej + Q.C×95)',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Total Good',
                  value: _formatNum(output?.totalGood),
                  valueColor: Colors.tealAccent,
                  subtitle: '((Good Wt - 0.1) / Converted AVG)',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Row 2: Total Rejection & Q.C (Multiplied Q.C Result)
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Total Rejection',
                  value: _formatNum(output?.totalRejection),
                  valueColor: Colors.redAccent,
                  subtitle: '((Rej Wt - Option) / Converted AVG)',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Q.C Result',
                  value: _formatNum(output?.qcResult),
                  valueColor: Colors.cyanAccent,
                  subtitle: output != null
                      ? '(${output!.enteredQc.toInt()} × 95)'
                      : '(Entered Q.C × 95)',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required Color valueColor,
    bool isFullWidth = false,
    String? subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF182238),
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: const Color(0xFF263352)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white54,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: isFullWidth ? 22 : 18,
              fontWeight: FontWeight.w900,
              color: valueColor,
              fontFamily: 'monospace',
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 9, color: Colors.white38),
            ),
          ],
        ],
      ),
    );
  }
}
