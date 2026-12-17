import 'package:flutter/material.dart';

enum NavOption { list, running, fresh }

class AppTopNavBar extends StatelessWidget {
  final NavOption selectedOption;
  final ValueChanged<NavOption> onOptionSelected;

  const AppTopNavBar({
    super.key,
    required this.selectedOption,
    required this.onOptionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: const Color(0xFF131B2E),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: const Color(0xFF263352)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildNavItem(
              label: 'List',
              option: NavOption.list,
              activeColor: const Color(0xFF0284C7),
              borderColor: const Color(0xFF38BDF8),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildNavItem(
              label: 'Running',
              option: NavOption.running,
              activeColor: const Color(0xFF059669),
              borderColor: const Color(0xFF34D399),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildNavItem(
              label: 'Fresh',
              option: NavOption.fresh,
              activeColor: const Color(0xFFD97706),
              borderColor: const Color(0xFFFBBF24),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required String label,
    required NavOption option,
    required Color activeColor,
    required Color borderColor,
  }) {
    final isSelected = selectedOption == option;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onOptionSelected(option),
        borderRadius: BorderRadius.circular(8.0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          decoration: BoxDecoration(
            color: isSelected ? activeColor : const Color(0xFF182238),
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(
              color: isSelected ? borderColor : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.4),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    )
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : Colors.white60,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
