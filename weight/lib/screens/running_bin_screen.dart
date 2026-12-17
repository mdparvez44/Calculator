import 'package:flutter/material.dart';
import 'package:weight/models/machine_list_item.dart';
import 'package:weight/services/calculator_evaluator.dart';
import 'package:weight/services/machine_storage_service.dart';
import 'package:weight/services/temporary_state_service.dart';
import 'package:weight/widgets/responsive_keypad.dart';
import 'package:weight/widgets/running_result_dialog.dart';
import 'package:weight/services/settings_service.dart';

enum RunningActiveField { rejectionWeight, goodWeight }

class RunningBinScreen extends StatefulWidget {
  const RunningBinScreen({super.key});

  @override
  State<RunningBinScreen> createState() => _RunningBinScreenState();
}

class _RunningBinScreenState extends State<RunningBinScreen> {
  // Machine Selection
  String _selectedMachineSeries = 'A1';

  // Manual Calculation Inputs (Clean initial state: '0')
  final _goodWeightController = TextEditingController(text: '0');
  final _rejWeightController = TextEditingController(text: '0');

  // Subtraction Options
  double _selectedRejectionOption = 0.21;
  bool _isCustomRejection = false;

  double _selectedGoodOption = 0.1;
  bool _isCustomGood = false;

  // Active Focused Field tracking (Default: Rejection Weight)
  RunningActiveField _activeField = RunningActiveField.rejectionWeight;

  // Saved List Record & Status
  MachineListItem? _listRecord;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _loadStateOnStartup();
  }

  @override
  void dispose() {
    _goodWeightController.dispose();
    _rejWeightController.dispose();
    super.dispose();
  }

  // Load temporary state if available; otherwise load machine baseline
  Future<void> _loadStateOnStartup() async {
    final tempState = await TemporaryStateService.getRunningTempState();

    if (tempState != null && tempState['hasTemporaryInput'] == true) {
      final machine = tempState['selectedMachine'] ?? 'A1';
      final record = await MachineStorageService.getRecordForMachine(machine);

      if (!mounted) return;
      setState(() {
        _selectedMachineSeries = machine;
        _goodWeightController.text = tempState['goodWeight'] ?? '0';
        _rejWeightController.text = tempState['rejWeight'] ?? '0';
        _selectedRejectionOption =
            (tempState['rejectionOption'] as num?)?.toDouble() ?? 0.21;
        _listRecord = record;

        final fieldName = tempState['activeField'] ?? '';
        if (fieldName == RunningActiveField.goodWeight.name) {
          _activeField = RunningActiveField.goodWeight;
        } else {
          _activeField = RunningActiveField.rejectionWeight;
        }

        if (record == null) {
          _errorMsg =
              'No saved List data found for this machine. Please add the machine in List first.';
        } else {
          _errorMsg = null;
        }
      });
    } else {
      await _loadListBaselineForMachine(_selectedMachineSeries);
    }
  }

  // Load saved List baseline data for active machine
  Future<void> _loadListBaselineForMachine(String mSeries) async {
    final record = await MachineStorageService.getRecordForMachine(mSeries);
    if (!mounted) return;
    setState(() {
      _selectedMachineSeries = mSeries;
      _listRecord = record;
      _activeField =
          RunningActiveField.rejectionWeight; // Reset focus to Rejection Weight
      _goodWeightController.text = '0';
      _rejWeightController.text = '0';

      if (record == null) {
        _errorMsg =
            'No saved List data found for this machine. Please add the machine in List first.';
      } else {
        _errorMsg = null;
      }
    });
  }

  // Auto-persist temporary state
  Future<void> _persistTempState() async {
    await TemporaryStateService.saveRunningTempState(
      selectedMachine: _selectedMachineSeries,
      goodWeight: _goodWeightController.text,
      rejWeight: _rejWeightController.text,
      rejectionOption: _selectedRejectionOption,
      activeField: _activeField.name,
      hasTemporaryInput: true,
    );
  }

  // Machine Shortcut '>' Button
  void _handleNextMachineShortcut() {
    final nextSeries =
        CalculatorEvaluator.getNextMachineSeries(_selectedMachineSeries);
    _loadListBaselineForMachine(nextSeries);
  }

  // Active Controller helper
  TextEditingController get _activeController {
    switch (_activeField) {
      case RunningActiveField.rejectionWeight:
        return _rejWeightController;
      case RunningActiveField.goodWeight:
        return _goodWeightController;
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

  // 3. 'CLEAR' button: Reset all working inputs on Running screen to '0' AND clear temporary state
  Future<void> _handleKeypadClear() async {
    setState(() {
      _goodWeightController.text = '0';
      _rejWeightController.text = '0';
      _activeField = RunningActiveField.rejectionWeight;
      _errorMsg = null;
    });
    await TemporaryStateService.clearRunningTempState();
  }

  // '✓' Button: Contextual Step-by-Step Navigation & Calculation Trigger
  void _handleCheckmarkFlow() {
    if (_listRecord == null) {
      setState(() {
        _errorMsg =
            'No saved List data found for this machine. Please add the machine in List first.';
      });
      return;
    }

    switch (_activeField) {
      case RunningActiveField.rejectionWeight:
        final rejWeight = double.tryParse(_rejWeightController.text.trim());
        if (rejWeight == null || rejWeight < 0) {
          setState(() {
            _errorMsg = 'Rejection Weight must be a valid numeric value.';
          });
          return;
        }

        setState(() {
          _activeField = RunningActiveField.goodWeight;
          _errorMsg = null;
        });
        _persistTempState();
        break;

      case RunningActiveField.goodWeight:
        _executeCalculationAndShowPopup();
        break;
    }
  }

  // Executes calculation and shows popup modal dialog
  void _executeCalculationAndShowPopup() {
    if (_listRecord == null) return;

    final rejWeight = double.tryParse(_rejWeightController.text.trim());
    if (rejWeight == null || rejWeight < 0) {
      setState(() {
        _errorMsg = 'Rejection Weight must be a valid numeric value.';
        _activeField = RunningActiveField.rejectionWeight;
      });
      return;
    }

    final goodWeight = double.tryParse(_goodWeightController.text.trim());
    if (goodWeight == null || goodWeight < 0) {
      setState(() {
        _errorMsg = 'Good Weight must be a valid numeric value.';
        _activeField = RunningActiveField.goodWeight;
      });
      return;
    }

    final out = CalculatorEvaluator.computeRunningBinOutput(
      listRecord: _listRecord!,
      goodWeight: goodWeight,
      rejectionWeight: rejWeight,
      selectedOption: _selectedRejectionOption,
      selectedGoodOption: _selectedGoodOption,
    );

    setState(() {
      _errorMsg = null;
      _goodWeightController.text = '0';
      _rejWeightController.text = '0';
      _activeField = RunningActiveField.rejectionWeight;
    });

    TemporaryStateService.clearRunningTempState();

    // Display Result Popup Dialog
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => RunningResultDialog(output: out),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Content Section (Scrollable)
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Error / Missing List Data Banner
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
                        const Icon(Icons.warning_amber_rounded,
                            color: Colors.redAccent, size: 20),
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

                // Retrieved List Baseline Status Bar
                if (_listRecord != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: const Color(0x2210B981),
                      border: Border.all(color: Colors.tealAccent),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_outline,
                            color: Colors.tealAccent, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'List Baseline for ${_listRecord!.machineSeries}: AVG ${_listRecord!.rawAvgWeight.toInt()} (${_listRecord!.convertedAvgWeight}) | Prev Good ${_listRecord!.previousGood.toInt()} | Prev Rej ${_listRecord!.previousRejection.toInt()}',
                            style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.tealAccent),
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
                      // Machine Series Header & Shortcut '>' Button Row
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF182238),
                                borderRadius: BorderRadius.circular(8),
                                border:
                                    Border.all(color: const Color(0xFF263352)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('MACHINE SERIES',
                                      style: TextStyle(
                                          fontSize: 9,
                                          color: Colors.white54,
                                          fontWeight: FontWeight.bold)),
                                  DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _selectedMachineSeries,
                                      isExpanded: true,
                                      dropdownColor: const Color(0xFF182238),
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.cyanAccent),
                                      items: CalculatorEvaluator
                                          .machineSeriesList
                                          .map((m) {
                                        return DropdownMenuItem<String>(
                                          value: m,
                                          child: Text(m),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          _loadListBaselineForMachine(val);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Machine Series '>' Shortcut Button
                          ElevatedButton(
                            onPressed: _handleNextMachineShortcut,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF059669),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Row(
                              children: [
                                Text('NEXT',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11)),
                                SizedBox(width: 2),
                                Text('>',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 18)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Rejection Weight & Good Weight Input Grid (Steps 1 & 2)
                      Row(
                        children: [
                          Expanded(
                            child: _buildSelectableInputBox(
                              label: '1. REJECTION WEIGHT (kg)',
                              controller: _rejWeightController,
                              field: RunningActiveField.rejectionWeight,
                              hint: '0',
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _buildSelectableInputBox(
                              label: '2. GOOD WEIGHT (kg)',
                              controller: _goodWeightController,
                              field: RunningActiveField.goodWeight,
                              hint: '0',
                            ),
                          ),
                        ],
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
                        Border.all(color: const Color(0xFF059669), width: 1.5),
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
                                color: Color(0xFF059669)),
                          ),
                          Text(
                            _activeField == RunningActiveField.rejectionWeight
                                ? 'Press ✓ for Good Wt'
                                : 'Press ✓ for RESULT POPUP',
                            style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.tealAccent),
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
                        ? const Color(0xFF059669)
                        : const Color(0xFF182238),
                    foregroundColor: isSelected ? Colors.white : Colors.white70,
                    side: BorderSide(
                      color: isSelected ? Colors.tealAccent : const Color(0xFF263352),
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
                        ? const Color(0xFF059669)
                        : const Color(0xFF182238),
                    foregroundColor: isSelected ? Colors.white : Colors.white70,
                    side: BorderSide(
                      color: isSelected ? Colors.tealAccent : const Color(0xFF263352),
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
    required RunningActiveField field,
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
          color: isFocused ? const Color(0x22059669) : const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isFocused ? Colors.tealAccent : const Color(0xFF263352),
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
                      color: isFocused ? Colors.tealAccent : Colors.white70,
                    ),
                  ),
                ),
                if (isFocused)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: const BoxDecoration(
                      color: Colors.tealAccent,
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
