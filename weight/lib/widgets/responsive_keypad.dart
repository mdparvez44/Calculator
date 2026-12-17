import 'package:flutter/material.dart';

class ResponsiveKeypad extends StatelessWidget {
  final ValueChanged<String> onKeyPress;
  final VoidCallback onDeleteDigit; // × button (deletes 1 digit)
  final VoidCallback onOperatorPlus; // + button
  final VoidCallback onEnterCalculate; // E button
  final VoidCallback onCheckmark; // ✓ button
  final VoidCallback onBackspace; // DEL button (clears active cell)
  final VoidCallback onClear; // CLEAR button (clears all working cells)

  const ResponsiveKeypad({
    super.key,
    required this.onKeyPress,
    required this.onDeleteDigit,
    required this.onOperatorPlus,
    required this.onEnterCalculate,
    required this.onCheckmark,
    required this.onBackspace,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final cellWidth = (availableWidth - 20) / 4;

        // Target row height: 52px on compact mobile up to 72px on large phones (slightly larger, ~12-15% increase)
        final targetRowHeight = (screenHeight * 0.078).clamp(52.0, 72.0);
        final aspectRatio = (cellWidth / targetRowHeight).clamp(0.9, 5.0);

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF131B2E),
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: const Color(0xFF263352), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Colors.black45,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Control Bar: DEL and CLEAR (50% / 50%)
              Row(
                children: [
                  Expanded(
                    child: Material(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(10.0),
                      child: InkWell(
                        onTap: onBackspace,
                        borderRadius: BorderRadius.circular(10.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10.0),
                            border: Border.all(color: const Color(0xFF263352)),
                          ),
                          alignment: Alignment.center,
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.backspace_outlined,
                                  size: 16, color: Colors.redAccent),
                              SizedBox(width: 5),
                              Text(
                                'DEL',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.redAccent,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Material(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(10.0),
                      child: InkWell(
                        onTap: onClear,
                        borderRadius: BorderRadius.circular(10.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10.0),
                            border: Border.all(color: const Color(0xFF263352)),
                          ),
                          alignment: Alignment.center,
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.refresh,
                                  size: 16, color: Colors.amberAccent),
                              SizedBox(width: 5),
                              Text(
                                'CLEAR',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.amberAccent,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // 4x4 Grid Layout matching exact spec:
              // 7  8  9  ×
              // 4  5  6  +
              // 1  2  3  E
              // 00 0  .  ✓
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 5,
                crossAxisSpacing: 5,
                childAspectRatio: aspectRatio,
                children: [
                  // Row 1: 7, 8, 9, ×
                  _buildDigitKey('7'),
                  _buildDigitKey('8'),
                  _buildDigitKey('9'),
                  _buildOperatorKey('×', onDeleteDigit,
                      color: Colors.amberAccent),

                  // Row 2: 4, 5, 6, +
                  _buildDigitKey('4'),
                  _buildDigitKey('5'),
                  _buildDigitKey('6'),
                  _buildOperatorKey('+', onOperatorPlus,
                      color: const Color(0xFF06B6D4)),

                  // Row 3: 1, 2, 3, E
                  _buildDigitKey('1'),
                  _buildDigitKey('2'),
                  _buildDigitKey('3'),
                  _buildEnterKey('E', onEnterCalculate),

                  // Row 4: 00, 0, ., ✓
                  _buildDigitKey('00'),
                  _buildDigitKey('0'),
                  _buildDigitKey('.'),
                  _buildCheckmarkKey(onCheckmark),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDigitKey(String text) {
    return Material(
      color: const Color(0xFF182238),
      borderRadius: BorderRadius.circular(10.0),
      child: InkWell(
        onTap: () => onKeyPress(text),
        borderRadius: BorderRadius.circular(10.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: const Color(0xFF263352)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOperatorKey(String symbol, VoidCallback onTap,
      {required Color color}) {
    return Material(
      color: const Color(0xFF1E293B),
      borderRadius: BorderRadius.circular(10.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              symbol,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnterKey(String label, VoidCallback onTap) {
    return Material(
      color: const Color(0xFF0284C7),
      borderRadius: BorderRadius.circular(10.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: const Color(0xFF38BDF8)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x660284C7),
                blurRadius: 4,
                offset: Offset(0, 2),
              )
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckmarkKey(VoidCallback onTap) {
    return Material(
      color: const Color(0xFF10B981),
      borderRadius: BorderRadius.circular(10.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: const Color(0xFF34D399)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x6610B981),
                blurRadius: 4,
                offset: Offset(0, 2),
              )
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          alignment: Alignment.center,
          child: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Icon(
              Icons.check,
              size: 26,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
