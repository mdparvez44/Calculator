import 'package:flutter/material.dart';
import 'package:weight/models/fresh_bin_output.dart';

class FreshResultDialog extends StatelessWidget {
  final FreshBinOutput output;

  const FreshResultDialog({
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
        side: const BorderSide(color: Color(0xFFD97706), width: 2.0),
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
                // Header Row: Title
                const Row(
                  children: [
                    Icon(Icons.inventory_2_outlined,
                        color: Color(0xFFD97706), size: 22),
                    SizedBox(width: 6),
                    Text(
                      'FRESH RESULT',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const Divider(color: Color(0xFF263352), height: 20),

                // Converted AVG Weight Row (Remains in decimal format as specified)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0x22D97706),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFD97706)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'AVG Weight (Converted)',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.amberAccent),
                        ),
                      ),
                      Text(
                        output.convertedAvgWeight.toString(),
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Colors.amberAccent,
                            fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                ),

                // Fresh Metrics (Truncated whole integers)
                _buildResultRow('Total Good', _formatNum(output.totalGood),
                    Colors.tealAccent),
                _buildResultRow('Total Rejection',
                    _formatNum(output.totalRejection), Colors.redAccent),
                _buildResultRow('Q.C Result (${output.enteredQc.toInt()} × 95)',
                    _formatNum(output.qcResult), Colors.cyanAccent),
                const SizedBox(height: 4),
                _buildResultRow('Total Tested', _formatNum(output.totalTested),
                    Colors.amberAccent,
                    isBold: true),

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
                    backgroundColor: const Color(0xFFD97706),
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
