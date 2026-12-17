import 'package:flutter/material.dart';
import 'package:weight/models/running_bin_output.dart';

class RunningResultDialog extends StatelessWidget {
  final RunningBinOutput output;

  const RunningResultDialog({
    super.key,
    required this.output,
  });

  // Truncate calculated metrics to whole integers (1234.78 -> 1234)
  String _formatNum(double val) {
    return val.truncate().toString();
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.85;

    return Dialog(
      backgroundColor: const Color(0xFF131B2E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
        side: const BorderSide(color: Color(0xFF059669), width: 2.0),
      ),
      insetPadding:
          const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18.0),
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Row: Title & Machine Series Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.analytics_outlined,
                            color: Color(0xFF059669), size: 22),
                        SizedBox(width: 6),
                        Text(
                          'RUNNING RESULT',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF059669),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        output.machineSeries,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(color: Color(0xFF263352), height: 20),

                // TOTAL Section
                const Text(
                  'TOTAL METRICS',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF34D399),
                      letterSpacing: 0.8),
                ),
                const SizedBox(height: 6),
                _buildResultRow('Total Good', _formatNum(output.totalGood),
                    Colors.tealAccent),
                _buildResultRow('Total Rejection',
                    _formatNum(output.totalRejection), Colors.redAccent),
                _buildResultRow('Total Tested', _formatNum(output.totalTested),
                    Colors.amberAccent,
                    isBold: true),
                const SizedBox(height: 12),

                // CURRENT Section
                const Text(
                  'CURRENT METRICS',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF38BDF8),
                      letterSpacing: 0.8),
                ),
                const SizedBox(height: 6),
                _buildResultRow('Current Good', _formatNum(output.currentGood),
                    Colors.lightBlueAccent),
                _buildResultRow('Current Rejection',
                    _formatNum(output.currentRejection), Colors.redAccent),
                _buildResultRow('Current Total',
                    _formatNum(output.currentTotal), Colors.cyanAccent,
                    isBold: true),
                const SizedBox(height: 12),

                // Q.C Row
                _buildResultRow('Q.C', '--', Colors.white38),
                const SizedBox(height: 16),

                // Button: ✓ OK
                ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.check, size: 20, color: Colors.white),
                  label: const Text(
                    'OK',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value, Color valueColor,
      {bool isBold = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF182238),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF263352)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isBold ? 13 : 12,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                color: Colors.white70,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 16 : 14,
              fontWeight: FontWeight.w900,
              color: valueColor,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}
