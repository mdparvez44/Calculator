import 'package:flutter/material.dart';

class CalculatorKeypad extends StatelessWidget {
  final ValueChanged<String> onKeyPress;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final VoidCallback onEnter;
  final VoidCallback? onNextField;
  final VoidCallback? onPrevField;
  final String enterLabel;

  const CalculatorKeypad({
    super.key,
    required this.onKeyPress,
    required this.onBackspace,
    required this.onClear,
    required this.onEnter,
    this.onNextField,
    this.onPrevField,
    this.enterLabel = 'ENTER',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF131B2E),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: const Color(0xFF263352)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Navigation Controls (Prev / Next Field)
          if (onPrevField != null || onNextField != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  if (onPrevField != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onPrevField,
                        icon: const Icon(Icons.arrow_back, size: 16),
                        label: const Text('PREV FIELD'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.cyanAccent,
                          side: const BorderSide(color: Color(0xFF263352)),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  if (onPrevField != null && onNextField != null)
                    const SizedBox(width: 8),
                  if (onNextField != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onNextField,
                        icon: const Icon(Icons.arrow_forward, size: 16),
                        label: const Text('NEXT FIELD'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.cyanAccent,
                          side: const BorderSide(color: Color(0xFF263352)),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                ],
              ),
            ),

          // Keypad Grid Layout (4x4)
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.35,
            children: [
              // Row 1
              _buildKey('7', () => onKeyPress('7')),
              _buildKey('8', () => onKeyPress('8')),
              _buildKey('9', () => onKeyPress('9')),
              _buildActionKey(
                label: 'DEL',
                icon: Icons.backspace_outlined,
                color: Colors.redAccent,
                onPressed: onBackspace,
              ),

              // Row 2
              _buildKey('4', () => onKeyPress('4')),
              _buildKey('5', () => onKeyPress('5')),
              _buildKey('6', () => onKeyPress('6')),
              _buildActionKey(
                label: 'CLR',
                icon: Icons.refresh,
                color: Colors.amberAccent,
                onPressed: onClear,
              ),

              // Row 3
              _buildKey('1', () => onKeyPress('1')),
              _buildKey('2', () => onKeyPress('2')),
              _buildKey('3', () => onKeyPress('3')),
              _buildKey('A', () => onKeyPress('A'), isAlpha: true),

              // Row 4
              _buildKey('0', () => onKeyPress('0')),
              _buildKey('.', () => onKeyPress('.')),
              _buildKey('-', () => onKeyPress('-')),
              _buildEnterKey(enterLabel, onEnter),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKey(String label, VoidCallback onTap, {bool isAlpha = false}) {
    return Material(
      color: const Color(0xFF182238),
      borderRadius: BorderRadius.circular(10.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: const Color(0xFF263352)),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isAlpha ? Colors.cyanAccent : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionKey({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: const Color(0xFF1E293B),
      borderRadius: BorderRadius.circular(10.0),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnterKey(String label, VoidCallback onPressed) {
    return Material(
      color: const Color(0xFF10B981),
      borderRadius: BorderRadius.circular(10.0),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF047857),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.keyboard_return, size: 20, color: Colors.white),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
