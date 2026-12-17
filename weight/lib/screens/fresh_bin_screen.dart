import 'package:flutter/material.dart';
import 'package:weight/services/calculator_evaluator.dart';
import 'package:weight/services/temporary_state_service.dart';
import 'package:weight/widgets/responsive_keypad.dart';
import 'package:weight/widgets/fresh_result_dialog.dart';
import 'package:weight/services/settings_service.dart';

enum FreshActiveField { avgWeight, rejectionWeight, goodWeight, qc }

class FreshBinScreen extends StatefulWidget {
  const FreshBinScreen({super.key});

  @override
  State<FreshBinScreen> createState() => _FreshBinScreenState();
}

class _FreshBinScreenState extends State<FreshBinScreen> {
  // Input Controllers / Buffers (Clean initial state: '0')
  final _avgWeightController = TextEditingController(text: '0');
  final _goodWeightController = TextEditingController(text: '0');
  final _rejWeightController = TextEditingController(text: '0');
  final _qcController = TextEditingController(text: '0');

  // Options
  double _selectedRejectionOption = 0.21;
  bool _isCustomRejection = false;

  double _selectedGoodOption = 0.1;
  bool _isCustomGood = false;

  // Active Focused Field tracking (Default: AVG Weight)
  FreshActiveField _activeField = FreshActiveField.avgWeight;

  // Status
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _loadStateOnStartup();
  }

  @override
  void dispose() {
    _avgWeightController.dispose();
    _goodWeightController.dispose();
    _rejWeightController.dispose();
    _qcController.dispose();
    super.dispose();
  }

  // Load temporary state if available
  Future<void> _loadStateOnStartup() async {
    final tempState = await TemporaryStateService.getFreshTempState();

    if (tempState != null && tempState['hasTemporaryInput'] == true) {
      if (!mounted) return;
      setState(() {
        _avgWeightController.text = tempState['avgWeight'] ?? '0';
        _goodWeightController.text = tempState['goodWeight'] ?? '0';
        _rejWeightController.text = tempState['rejWeight'] ?? '0';
        _qcController.text = tempState['qc'] ?? '0';
        _selectedRejectionOption =
            (tempState['rejectionOption'] as num?)?.toDouble() ?? 0.21;

        final fieldName = tempState['activeField'] ?? '';
        if (fieldName == FreshActiveField.rejectionWeight.name) {
          _activeField = FreshActiveField.rejectionWeight;
        } else if (fieldName == FreshActiveField.goodWeight.name) {
          _activeField = FreshActiveField.goodWeight;
        } else if (fieldName == FreshActiveField.qc.name) {
          _activeField = FreshActiveField.qc;
        } else {
          _activeField = FreshActiveField.avgWeight;
        }
      });
    }
  }

  // Auto-persist temporary state
  Future<void> _persistTempState() async {
    await TemporaryStateService.saveFreshTempState(
      avgWeight: _avgWeightController.text,
      goodWeight: _goodWeightController.text,
      rejWeight: _rejWeightController.text,
      qc: _qcController.text,
      rejectionOption: _selectedRejectionOption,
      activeField: _activeField.name,
      hasTemporaryInput: true,
    );
  }

  // Active Controller helper
  TextEditingController get _activeController {
    switch (_activeField) {
      case FreshActiveField.avgWeight:
        return _avgWeightController;
      case FreshActiveField.rejectionWeight:
        return _rejWeightController;
      case FreshActiveField.goodWeight:
        return _goodWeightController;
      case FreshActiveField.qc:
        return _qcController;
    }
  }

  // Keypad Operations
  void _handleKeypadDigit(String text) {
    final controller = _activeController;
    final current = controller.text;

    // Replace initial single zero '0' unless entering decimal '.'
    if (current == '0' && text != '.') {
      setState(() {
        controller.text = text;
      });
    } else {
      if (text == '.' && current.contains('.')) return;
      setState(() {
        controller.text = current + text;
      });
    }
    _persistTempState();
  }

  // 1. '×' button: Delete single last digit from active cell (234 -> 23 -> 2 -> 0)
  void _handleDeleteDigit() {
    final controller = _activeController;
    final current = controller.text;

    setState(() {
      if (current.length <= 1) {
        controller.text = '0';
      } else {
        controller.text = current.substring(0, current.length - 1);
      }
    });
    _persistTempState();
  }

  // 2. 'DEL' button: Delete entire active input/cell (234 -> 0)
  void _handleKeypadBackspace() {
    setState(() {
      _activeController.text = '0';
    });
    _persistTempState();
  }

  // 3. 'CLEAR' button: Reset working inputs to '0' AND clear persistent temporary state
  Future<void> _handleKeypadClear() async {
    setState(() {
      _avgWeightController.text = '0';
      _goodWeightController.text = '0';
      _rejWeightController.text = '0';
      _qcController.text = '0';
      _activeField = FreshActiveField.avgWeight;
      _errorMsg = null;
    });
    await TemporaryStateService.clearFreshTempState();
  }

  // '✓' Button: Contextual 4-Step Navigation Flow
  // Sequence: AVG Weight -> Rejection Weight -> Good Weight -> Q.C -> Result Popup
  void _handleCheckmarkFlow() {
    switch (_activeField) {
      case FreshActiveField.avgWeight:
        final rawAvg = double.tryParse(_avgWeightController.text.trim());
        if (rawAvg == null || rawAvg <= 0) {
          setState(() {
            _errorMsg =
                'AVG Weight must be entered as a positive number (e.g. 166).';
          });
          return;
        }
        setState(() {
          _activeField = FreshActiveField.rejectionWeight;
          _errorMsg = null;
        });
        _persistTempState();
        break;

      case FreshActiveField.rejectionWeight:
        final rejWeight = double.tryParse(_rejWeightController.text.trim());
        if (rejWeight == null || rejWeight < 0) {
          setState(() {
            _errorMsg = 'Rejection Weight must be a valid numeric value.';
          });
          return;
        }
        setState(() {
          _activeField = FreshActiveField.goodWeight;
          _errorMsg = null;
        });
        _persistTempState();
        break;

      case FreshActiveField.goodWeight:
        final goodWeight = double.tryParse(_goodWeightController.text.trim());
        if (goodWeight == null || goodWeight < 0) {
          setState(() {
            _errorMsg = 'Good Weight must be a valid numeric value.';
          });
          return;
        }
        setState(() {
          _activeField = FreshActiveField.qc;
          _errorMsg = null;
        });
        _persistTempState();
        break;

      case FreshActiveField.qc:
        _executeCalculationAndShowPopup();
        break;
    }
  }

  // Executes Fresh calculation and shows FreshResultDialog modal popup
  void _executeCalculationAndShowPopup() {
    final rawAvg = double.tryParse(_avgWeightController.text.trim());
    if (rawAvg == null || rawAvg <= 0) {
      setState(() {
        _errorMsg =
            'AVG Weight must be entered as a positive number (e.g. 166).';
        _activeField = FreshActiveField.avgWeight;
      });
      return;
    }

    final rejWeight = double.tryParse(_rejWeightController.text.trim());
    if (rejWeight == null || rejWeight < 0) {
      setState(() {
        _errorMsg = 'Rejection Weight must be a valid numeric value.';
        _activeField = FreshActiveField.rejectionWeight;
      });
      return;
    }

    final goodWeight = double.tryParse(_goodWeightController.text.trim());
    if (goodWeight == null || goodWeight < 0) {
      setState(() {
        _errorMsg = 'Good Weight must be a valid numeric value.';
        _activeField = FreshActiveField.goodWeight;
      });
      return;
    }

    final enteredQc = double.tryParse(_qcController.text.trim());
    if (enteredQc == null || enteredQc < 0) {
      setState(() {
        _errorMsg = 'Q.C must be a valid non-negative number (e.g. 1).';
        _activeField = FreshActiveField.qc;
      });
      return;
    }

    final out = CalculatorEvaluator.computeFreshBinOutput(
      rawAvgWeight: rawAvg,
      goodWeight: goodWeight,
      rejectionWeight: rejWeight,
      enteredQc: enteredQc,
      selectedOption: _selectedRejectionOption,
      selectedGoodOption: _selectedGoodOption,
    );

    setState(() {
      _errorMsg = null;
      _avgWeightController.text = '0';
      _goodWeightController.text = '0';
      _rejWeightController.text = '0';
      _qcController.text = '0';
      _activeField = FreshActiveField.avgWeight;
    });

    TemporaryStateService.clearFreshTempState();

    // Display Result Popup Dialog
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => FreshResultDialog(output: out),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rawAvgVal = double.tryParse(_avgWeightController.text.trim()) ?? 0.0;
    final convertedAvgVal = CalculatorEvaluator.convertAverageWeight(rawAvgVal);
    final enteredQcVal = double.tryParse(_qcController.text.trim()) ?? 0.0;
    final qcResultVal = CalculatorEvaluator.calculateQcResult(enteredQcVal);

    return Column(
      children: [
        // Content Section (Scrollable)
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Error Banner
                if (_errorMsg != null)
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: const Color(0x33F43F5E),
                      border: Border.all(color: Colors.redAccent),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: Colors.redAccent, size: 18),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _errorMsg!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Inputs Form Area
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131B2E),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF263352)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // AVG Weight Input Box (Step 1)
                      _buildSelectableInputBox(
                        label: '1. AVG WEIGHT (3-digit e.g. 166)',
                        subtitle:
                            'Converted: $convertedAvgVal (Rule: 166 -> 0.00166)',
                        controller: _avgWeightController,
                        field: FreshActiveField.avgWeight,
                        hint: '0',
                      ),
                      const SizedBox(height: 6),

                      // Rejection Weight & Good Weight Input Grid (Steps 2 & 3)
                      Row(
                        children: [
                          Expanded(
                            child: _buildSelectableInputBox(
                              label: '2. REJECTION WEIGHT (kg)',
                              controller: _rejWeightController,
                              field: FreshActiveField.rejectionWeight,
                              hint: '0',
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _buildSelectableInputBox(
                              label: '3. GOOD WEIGHT (kg)',
                              controller: _goodWeightController,
                              field: FreshActiveField.goodWeight,
                              hint: '0',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Q.C Input Box (Step 4)
                      _buildSelectableInputBox(
                        label: '4. Q.C INPUT (Multiply by ${SettingsService.instance.qcConstant % 1 == 0 ? SettingsService.instance.qcConstant.toInt() : SettingsService.instance.qcConstant})',
                        subtitle:
                            'Q.C Result = ${enteredQcVal.toInt()} × ${SettingsService.instance.qcConstant % 1 == 0 ? SettingsService.instance.qcConstant.toInt() : SettingsService.instance.qcConstant} = ${qcResultVal.toInt()}',
                        controller: _qcController,
                        field: FreshActiveField.qc,
                        hint: '0',
                      ),
                      const SizedBox(height: 8),
                      _buildGoodOptionsRow(),
                      const SizedBox(height: 8),
                      _buildRejectionOptionsRow(),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Active Keypad Buffer Display Box
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: const Color(0xFFD97706), width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'INPUT DISPLAY (${_activeField.name.toUpperCase()})',
                            style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFD97706)),
                          ),
                          Text(
                            _activeField == FreshActiveField.qc
                                ? 'Press ✓ for RESULT POPUP'
                                : 'Press ✓ for NEXT step',
                            style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.amberAccent),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _activeController.text.isEmpty
                            ? '0'
                            : _activeController.text,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),

        // Keypad Pinned at Bottom
        ResponsiveKeypad(
          onKeyPress: _handleKeypadDigit,
          onDeleteDigit: _handleDeleteDigit,
          onOperatorPlus: () {},
          onEnterCalculate: _executeCalculationAndShowPopup,
          onCheckmark: _handleCheckmarkFlow,
          onBackspace: _handleKeypadBackspace,
          onClear: _handleKeypadClear,
        ),
      ],
    );
  }

  Widget _buildRejectionOptionsRow() {
    final options = SettingsService.instance.rejectionOptions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'REJECTION OPTIONS',
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white54),
        ),
        const SizedBox(height: 4),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: options.map((opt) {
              final isCstm = opt.toUpperCase() == 'CSTM';
              final numericVal = isCstm ? null : double.tryParse(opt);
              final isSelected = isCstm
                  ? _isCustomRejection
                  : (!_isCustomRejection && _selectedRejectionOption == numericVal);

              final label = isCstm
                  ? (_isCustomRejection
                      ? 'CSTM (${_selectedRejectionOption % 1 == 0 ? _selectedRejectionOption.toInt() : _selectedRejectionOption})'
                      : 'CSTM')
                  : opt;

              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: OutlinedButton(
                  onPressed: () {
                    if (isCstm) {
                      _promptCustomRejectionDialog();
                    } else if (numericVal != null) {
                      setState(() {
                        _selectedRejectionOption = numericVal;
                        _isCustomRejection = false;
                      });
                      _persistTempState();
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: isSelected
                        ? const Color(0xFFD97706)
                        : const Color(0xFF182238),
                    foregroundColor: isSelected ? Colors.white : Colors.white70,
                    side: BorderSide(
                      color: isSelected ? Colors.amberAccent : const Color(0xFF263352),
                      width: isSelected ? 1.5 : 1,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
                      fontSize: 12,
                      color: isSelected ? Colors.white : Colors.white70,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildGoodOptionsRow() {
    final options = SettingsService.instance.enabledGoodOptions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'GOOD OPTIONS',
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white54),
        ),
        const SizedBox(height: 4),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: options.map((opt) {
              final isCstm = opt.toUpperCase() == 'CSTM';
              final numericVal = isCstm ? null : double.tryParse(opt);
              final isSelected = isCstm
                  ? _isCustomGood
                  : (!_isCustomGood && _selectedGoodOption == numericVal);

              final label = isCstm
                  ? (_isCustomGood
                      ? 'CSTM (${_selectedGoodOption % 1 == 0 ? _selectedGoodOption.toInt() : _selectedGoodOption})'
                      : 'CSTM')
                  : opt;

              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: OutlinedButton(
                  onPressed: () {
                    if (isCstm) {
                      _promptCustomGoodDialog();
                    } else if (numericVal != null) {
                      setState(() {
                        _selectedGoodOption = numericVal;
                        _isCustomGood = false;
                      });
                      _persistTempState();
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: isSelected
                        ? const Color(0xFFD97706)
                        : const Color(0xFF182238),
                    foregroundColor: isSelected ? Colors.white : Colors.white70,
                    side: BorderSide(
                      color: isSelected ? Colors.amberAccent : const Color(0xFF263352),
                      width: isSelected ? 1.5 : 1,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
                      fontSize: 12,
                      color: isSelected ? Colors.white : Colors.white70,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  void _promptCustomRejectionDialog() {
    final ctrl = TextEditingController(
        text: _isCustomRejection ? _selectedRejectionOption.toString() : '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Custom Rejection Subtraction'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Subtraction Value (kg)',
            hintText: 'e.g. 5.5',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(ctrl.text.trim());
              if (val != null && val >= 0) {
                setState(() {
                  _selectedRejectionOption = val;
                  _isCustomRejection = true;
                });
                _persistTempState();
                Navigator.pop(ctx);
              }
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }

  void _promptCustomGoodDialog() {
    final ctrl = TextEditingController(
        text: _isCustomGood ? _selectedGoodOption.toString() : '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Custom Good Subtraction'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Subtraction Value (kg)',
            hintText: 'e.g. 0.2',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(ctrl.text.trim());
              if (val != null && val >= 0) {
                setState(() {
                  _selectedGoodOption = val;
                  _isCustomGood = true;
                });
                _persistTempState();
                Navigator.pop(ctx);
              }
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectableInputBox({
    required String label,
    required TextEditingController controller,
    required FreshActiveField field,
    String? subtitle,
    String? hint,
  }) {
    final isFocused = _activeField == field;

    return InkWell(
      onTap: () {
        setState(() {
          _activeField = field;
        });
        _persistTempState();
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isFocused ? const Color(0x22D97706) : const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isFocused ? Colors.amberAccent : const Color(0xFF263352),
            width: isFocused ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: isFocused ? Colors.amberAccent : Colors.white70,
                    ),
                  ),
                ),
                if (isFocused)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: const BoxDecoration(
                      color: Colors.amberAccent,
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                    ),
                    child: const Text('EDITING',
                        style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: Colors.black)),
                  ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(subtitle,
                  style:
                      const TextStyle(fontSize: 10, color: Colors.amberAccent)),
            ],
            const SizedBox(height: 3),
            Text(
              controller.text.isEmpty ? (hint ?? '0') : controller.text,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: controller.text.isEmpty ? Colors.white24 : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
