import 'package:flutter/material.dart';
import 'package:weight/models/running_bin_output.dart';

class RunningResultCard extends StatelessWidget {
  final RunningBinOutput? output;

  const RunningResultCard({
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
        border: Border.all(color: const Color(0xFF059669), width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33059669),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Row 1: Total Good & Total Rejection
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Total Good',
                  value: _formatNum(output?.totalGood),
                  valueColor: Colors.tealAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Total Rejection',
                  value: _formatNum(output?.totalRejection),
                  valueColor: Colors.redAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Row 2: Total Tested
          _buildMetricTile(
            title: 'Total Tested',
            value: _formatNum(output?.totalTested),
            valueColor: Colors.amberAccent,
            isFullWidth: true,
            subtitle: '(Total Good + Total Rejection + 95)',
          ),
          const SizedBox(height: 8),

          // Row 3: Current Total & Current Good
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Current Total',
                  value: _formatNum(output?.currentTotal),
                  valueColor: Colors.cyanAccent,
                  subtitle: '(Current Good + Current Rej + 95)',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Current Good',
                  value: _formatNum(output?.currentGood),
                  valueColor: Colors.lightBlueAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Row 4: Current Rejection & Q.C
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Current Rejection',
                  value: _formatNum(output?.currentRejection),
                  valueColor: Colors.redAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Q.C',
                  value: '--',
                  valueColor: Colors.white38,
                  subtitle: '(Reserved)',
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
