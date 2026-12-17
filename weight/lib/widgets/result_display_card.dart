import 'package:flutter/material.dart';
import 'package:weight/models/calculation_result.dart';

class ResultDisplayCard extends StatelessWidget {
  final RunningBinResult? runningResult;
  final FreshBinResult? freshResult;
  final VoidCallback? onReset;

  const ResultDisplayCard({
    super.key,
    this.runningResult,
    this.freshResult,
    this.onReset,
  });

  String _formatNum(double val) {
    if (val % 1 == 0) {
      return val.toInt().toString();
    }
    return val.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    if (runningResult != null) {
      final r = runningResult!;
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 12.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: const Color(0xFF131B2E),
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: Colors.cyanAccent, width: 2.0),
          boxShadow: const [
            BoxShadow(
              color: Colors.cyanAccent,
              blurRadius: 10,
              spreadRadius: -2,
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.check_circle,
                        color: Color(0xFF10B981), size: 20),
                    SizedBox(width: 6),
                    Text(
                      'Running Bin Calculation',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
                if (onReset != null)
                  IconButton(
                    icon: const Icon(Icons.refresh,
                        color: Colors.white70, size: 20),
                    onPressed: onReset,
                    tooltip: 'New Calculation',
                  ),
              ],
            ),
            const Divider(color: Color(0xFF263352), height: 16),

            // Machine Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF182238),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Text('Machine: ',
                      style: TextStyle(color: Colors.white70, fontSize: 16)),
                  Text(
                    r.machineNo,
                    style: const TextStyle(
                      color: Colors.cyanAccent,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Weight Specs
            _buildSection(
              title: 'Weight Specs',
              children: [
                _buildRow('Average Weight:', r.averageWeight.toString()),
                _buildRow(
                    'Converted Weight:', r.convertedAverageWeight.toString(),
                    isHighlight: true),
              ],
            ),
            const SizedBox(height: 8),

            // Shift Inputs
            _buildSection(
              title: 'Current Shift Inputs',
              children: [
                _buildRow('Good Weight:', '${r.goodWeight} kg'),
                _buildRow('Rejection Weight:', '${r.rejectionWeight} kg'),
                _buildRow(
                    'Subtraction Option:', r.selectedSubtraction.toString()),
              ],
            ),
            const SizedBox(height: 8),

            // Previous Shift Data
            _buildSection(
              title: 'Previous Shift',
              children: [
                _buildRow('Previous Good:', _formatNum(r.previousGood)),
                _buildRow(
                    'Previous Rejection:', _formatNum(r.previousRejection)),
              ],
            ),
            const SizedBox(height: 8),

            // Current Shift Production
            _buildSection(
              title: 'Current Shift Production',
              highlightColor: const Color(0xFF0284C7),
              children: [
                _buildRow('Current Good:', _formatNum(r.currentGood),
                    isBig: true, valueColor: Colors.lightBlueAccent),
                _buildRow('Current Rejection:', _formatNum(r.currentRejection),
                    isBig: true, valueColor: Colors.redAccent),
              ],
            ),
            const SizedBox(height: 8),

            // Grand Totals
            _buildSection(
              title: 'Total Production Summary',
              highlightColor: const Color(0xFF059669),
              children: [
                _buildRow('Total Good:', _formatNum(r.totalGood),
                    isBig: true, valueColor: Colors.tealAccent),
                _buildRow('Total Rejection:', _formatNum(r.totalRejection),
                    isBig: true, valueColor: Colors.redAccent),
                const Divider(color: Colors.white24, height: 16),
                _buildRow(
                  'Total Tested:',
                  _formatNum(r.totalTested),
                  isGrandTotal: true,
                ),
                const SizedBox(height: 4),
                const Text(
                  '(Formula: Total Good + Total Rejection + 95)',
                  style: TextStyle(color: Colors.white38, fontSize: 10),
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (freshResult != null) {
      final f = freshResult!;
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 12.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: const Color(0xFF131B2E),
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: const Color(0xFF10B981), width: 2.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.check_circle,
                        color: Color(0xFF10B981), size: 20),
                    SizedBox(width: 6),
                    Text(
                      'Fresh Bin Calculation',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10B981)),
                    ),
                  ],
                ),
                if (onReset != null)
                  IconButton(
                    icon: const Icon(Icons.refresh,
                        color: Colors.white70, size: 20),
                    onPressed: onReset,
                  ),
              ],
            ),
            const Divider(color: Color(0xFF263352), height: 16),
            Text('Machine: ${f.machineNo}',
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 8),
            _buildRow('Average Weight:', f.averageWeight.toString()),
            _buildRow('Converted Weight:', f.convertedAverageWeight.toString(),
                isHighlight: true),
            _buildRow('Good Weight:', '${f.goodWeight} kg'),
            _buildRow('Rejection Weight:', '${f.rejectionWeight} kg'),
            const Divider(color: Colors.white24, height: 16),
            _buildRow('Good Pieces:', _formatNum(f.goodPieces),
                valueColor: Colors.tealAccent, isBig: true),
            _buildRow('Rejection Pieces:', _formatNum(f.rejectionPieces),
                valueColor: Colors.redAccent, isBig: true),
            _buildRow('Total Tested:', _formatNum(f.totalTested),
                isGrandTotal: true),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
    Color? highlightColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: highlightColor != null
            ? highlightColor.withValues(alpha: 0.15)
            : const Color(0xFF182238),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlightColor != null
              ? highlightColor.withValues(alpha: 0.4)
              : const Color(0xFF263352),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white54,
                letterSpacing: 0.5),
          ),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRow(
    String label,
    String value, {
    bool isHighlight = false,
    bool isBig = false,
    bool isGrandTotal = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isGrandTotal ? 16 : 13,
              fontWeight: isGrandTotal ? FontWeight.bold : FontWeight.normal,
              color: isGrandTotal ? Colors.amberAccent : Colors.white70,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isGrandTotal ? 22 : (isBig ? 16 : 14),
              fontWeight: (isBig || isGrandTotal || isHighlight)
                  ? FontWeight.bold
                  : FontWeight.normal,
              color: isGrandTotal
                  ? Colors.amberAccent
                  : (valueColor ??
                      (isHighlight ? Colors.cyanAccent : Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
