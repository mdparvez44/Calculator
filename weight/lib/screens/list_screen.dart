import 'package:flutter/material.dart';
import 'package:weight/models/machine_list_item.dart';
import 'package:weight/services/calculator_evaluator.dart';
import 'package:weight/services/machine_storage_service.dart';
import 'package:weight/services/temporary_state_service.dart';
import 'package:weight/widgets/responsive_keypad.dart';
import 'saved_data_screen.dart';

enum ListActiveField { avgWeight, previousGood, previousRejection }

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  // Machine Selection
  String _selectedMachineSeries = 'A1';

  // Input Controllers / Buffers (Clean initial state: '0')
  final _avgWeightBuffer = TextEditingController(text: '0');
  final _prevGoodBuffer = TextEditingController(text: '0');
  final _prevRejBuffer = TextEditingController(text: '0');

  // Currently focused field for keypad input (Default: AVG Weight)
  ListActiveField _activeField = ListActiveField.avgWeight;

  // Track if user has entered temporary input in current session
  bool _hasUserEnteredInput = false;

  // Saved record status
  MachineListItem? _loadedRecord;
  String? _notificationMsg;
  bool _isErrorNotification = false;

  @override
  void initState() {
    super.initState();
    _loadStateOnStartup();
  }

  @override
  void dispose() {
    _avgWeightBuffer.dispose();
    _prevGoodBuffer.dispose();
    _prevRejBuffer.dispose();
    super.dispose();
  }

  // Startup State Loading: Check temporary unfinished input first, then saved permanent baseline
  Future<void> _loadStateOnStartup() async {
    final tempState = await TemporaryStateService.getListTempState();

    if (tempState != null && tempState['hasTemporaryInput'] == true) {
      if (!mounted) return;
      // Restore unfinished temporary input
      setState(() {
        _selectedMachineSeries = tempState['selectedMachine'] ?? 'A1';
        _avgWeightBuffer.text = tempState['avgWeight'] ?? '0';
        _prevGoodBuffer.text = tempState['prevGood'] ?? '0';
        _prevRejBuffer.text = tempState['prevRej'] ?? '0';
        _hasUserEnteredInput = true;

        final fieldName = tempState['activeField'] ?? '';
        if (fieldName == ListActiveField.previousGood.name) {
          _activeField = ListActiveField.previousGood;
        } else if (fieldName == ListActiveField.previousRejection.name) {
          _activeField = ListActiveField.previousRejection;
        } else {
          _activeField = ListActiveField.avgWeight;
        }
      });
      // Also fetch permanent record status for indicator banner
      final record = await MachineStorageService.getRecordForMachine(
          _selectedMachineSeries);
      if (!mounted) return;
      setState(() {
        _loadedRecord = record;
      });
    } else {
      // Clean start for machine
      await _loadRecordForMachine(_selectedMachineSeries);
    }
  }

  // Load saved record for machine
  Future<void> _loadRecordForMachine(String mSeries) async {
    final record = await MachineStorageService.getRecordForMachine(mSeries);
    if (!mounted) return;
    setState(() {
      _selectedMachineSeries = mSeries;
      _loadedRecord = record;

      if (record != null) {
        _avgWeightBuffer.text =
            record.rawAvgWeight.toInt() == record.rawAvgWeight
                ? record.rawAvgWeight.toInt().toString()
                : record.rawAvgWeight.toString();
        _prevGoodBuffer.text =
            record.previousGood.toInt() == record.previousGood
                ? record.previousGood.toInt().toString()
                : record.previousGood.toString();
        _prevRejBuffer.text =
            record.previousRejection.toInt() == record.previousRejection
                ? record.previousRejection.toInt().toString()
                : record.previousRejection.toString();
        _hasUserEnteredInput = false;
      } else {
        // Clean start with '0' inputs
        _avgWeightBuffer.text = '0';
        _prevGoodBuffer.text = '0';
        _prevRejBuffer.text = '0';
        _hasUserEnteredInput = false;
      }

      // Reset focus to AVG Weight on machine load
      _activeField = ListActiveField.avgWeight;
    });
  }

  // Auto-persist temporary unfinished state whenever user inputs values
  Future<void> _persistTempState() async {
    _hasUserEnteredInput = true;
    await TemporaryStateService.saveListTempState(
      selectedMachine: _selectedMachineSeries,
      avgWeight: _avgWeightBuffer.text,
      prevGood: _prevGoodBuffer.text,
      prevRej: _prevRejBuffer.text,
      activeField: _activeField.name,
      hasTemporaryInput: true,
    );
  }

  // Machine Shortcut '>' Button: Advances to next unsaved machine, or next in sequence
  Future<void> _handleNextMachineShortcut() async {
    final savedRecords = await MachineStorageService.getAllSavedRecords();
    final nextUnsaved = CalculatorEvaluator.getNextUnsavedMachineSeries(
        _selectedMachineSeries, savedRecords.keys.toSet());
    final nextSeries = nextUnsaved ??
        CalculatorEvaluator.getNextMachineSeries(_selectedMachineSeries);
    await _loadRecordForMachine(nextSeries);
  }

  // Open Saved Data Screen View
  void _handleOpenSavedDataScreen() {
    Navigator.of(context)
        .push(
      MaterialPageRoute(builder: (_) => const SavedDataScreen()),
    )
        .then((_) {
      // Refresh current machine record when returning from Saved Data screen
      if (mounted) {
        _loadRecordForMachine(_selectedMachineSeries);
      }
    });
  }

  // Active Controller helper
  TextEditingController get _activeController {
    switch (_activeField) {
      case ListActiveField.avgWeight:
        return _avgWeightBuffer;
      case ListActiveField.previousGood:
        return _prevGoodBuffer;
      case ListActiveField.previousRejection:
        return _prevRejBuffer;
    }
  }

  // Keypad Handlers
  void _handleKeypadDigit(String text) {
    setState(() {
      _notificationMsg = null;
      final controller = _activeController;
      final current = controller.text;

      // Replace initial single zero '0' unless entering decimal '.'
      if (current == '0' && text != '.') {
        controller.text = text;
      } else {
        // Prevent duplicate decimal points in a number segment
        if (text == '.') {
          final lastSegment = current.split(RegExp(r'[\+\_]')).last;
          if (lastSegment.contains('.')) return;
        }
        controller.text = current + text;
      }
    });
    _persistTempState();
  }

  void _handleOperator(String op) {
    setState(() {
      _notificationMsg = null;
      final controller = _activeController;
      final current = controller.text.trim();

      if (current.isEmpty || current == '0') return;

      // Prevent consecutive operators
      if (current.endsWith('+') || current.endsWith('_')) {
        controller.text = current.substring(0, current.length - 1) + op;
      } else {
        controller.text = '$current $op ';
      }
    });
    _persistTempState();
  }

  // 1. '×' button: Delete single last digit from active cell (234 -> 23 -> 2 -> 0)
  void _handleDeleteDigit() {
    setState(() {
      _notificationMsg = null;
      final controller = _activeController;
      final current = controller.text;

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
      _notificationMsg = null;
      _activeController.text = '0';
    });
    _persistTempState();
  }

  // 3. 'CLEAR' button: Reset working inputs to '0' AND clear persistent temporary state
  Future<void> _handleKeypadClear() async {
    setState(() {
      _notificationMsg = null;
      _avgWeightBuffer.text = '0';
      _prevGoodBuffer.text = '0';
      _prevRejBuffer.text = '0';
      _hasUserEnteredInput = false;
    });
    await TemporaryStateService.clearListTempState();
  }

  // 'E' (Enter / Calculate) Button: Evaluates expression (e.g. 5000 + 3000 -> 8000)
  void _handleEnterCalculate() {
    setState(() {
      _notificationMsg = null;
      final controller = _activeController;
      final expr = controller.text.trim();

      if (expr.isEmpty) return;

      final evaluated = CalculatorEvaluator.evaluateExpression(expr);
      if (evaluated != null) {
        final formattedResult = evaluated % 1 == 0
            ? evaluated.toInt().toString()
            : evaluated.toStringAsFixed(2);

        controller.text = formattedResult;
        _notificationMsg = 'Calculated: $expr = $formattedResult';
        _isErrorNotification = false;
      } else {
        _notificationMsg = 'Invalid expression.';
        _isErrorNotification = true;
      }
    });
    _persistTempState();
  }

  // '✓' Button: Contextual Step-by-Step Navigation Flow
  // Sequence: AVG Weight -> Previous Good -> Previous Rejection -> Save Record
  Future<void> _handleCheckmarkFlow() async {
    setState(() {
      _notificationMsg = null;
    });

    // Evaluate active field math expression if present before advancing
    if (_activeController.text.contains('+') ||
        _activeController.text.contains('_')) {
      _handleEnterCalculate();
    }

    switch (_activeField) {
      case ListActiveField.avgWeight:
        final rawAvg = double.tryParse(_avgWeightBuffer.text.trim());
        if (rawAvg == null || rawAvg <= 0) {
          setState(() {
            _notificationMsg =
                'AVG Weight must be entered as a positive number (e.g. 166).';
            _isErrorNotification = true;
          });
          return;
        }
        setState(() {
          _activeField = ListActiveField.previousGood;
          _notificationMsg = 'AVG Weight confirmed. Next: Enter Previous Good.';
          _isErrorNotification = false;
        });
        _persistTempState();
        break;

      case ListActiveField.previousGood:
        final prevGood = double.tryParse(_prevGoodBuffer.text.trim());
        if (prevGood == null || prevGood < 0) {
          setState(() {
            _notificationMsg = 'Previous Good must be a valid number.';
            _isErrorNotification = true;
          });
          return;
        }
        setState(() {
          _activeField = ListActiveField.previousRejection;
          _notificationMsg =
              'Previous Good confirmed. Next: Enter Previous Rejection.';
          _isErrorNotification = false;
        });
        _persistTempState();
        break;

      case ListActiveField.previousRejection:
        await _handleSaveRecord();
    }
  }

  // Save Record implementation
  Future<void> _handleSaveRecord() async {
    final rawAvg = double.tryParse(_avgWeightBuffer.text.trim());
    if (rawAvg == null || rawAvg <= 0) {
      setState(() {
        _notificationMsg =
            'AVG Weight must be entered as a positive number (e.g. 166).';
        _isErrorNotification = true;
        _activeField = ListActiveField.avgWeight;
      });
      return;
    }

    final prevGood = double.tryParse(_prevGoodBuffer.text.trim());
    if (prevGood == null || prevGood < 0) {
      setState(() {
        _notificationMsg = 'Previous Good must be a valid number.';
        _isErrorNotification = true;
        _activeField = ListActiveField.previousGood;
      });
      return;
    }

    final prevRej = double.tryParse(_prevRejBuffer.text.trim());
    if (prevRej == null || prevRej < 0) {
      setState(() {
        _notificationMsg = 'Previous Rejection must be a valid number.';
        _isErrorNotification = true;
        _activeField = ListActiveField.previousRejection;
      });
      return;
    }

    final savedMachineName = _selectedMachineSeries;
    final convertedAvg = CalculatorEvaluator.convertAverageWeight(rawAvg);

    final newItem = MachineListItem(
      machineSeries: savedMachineName,
      rawAvgWeight: rawAvg,
      convertedAvgWeight: convertedAvg,
      previousGood: prevGood,
      previousRejection: prevRej,
    );

    // 1. Save permanent record to storage (Insert or Update)
    await MachineStorageService.saveMachineRecord(newItem);

    // 2. Clear temporary unfinished state
    await TemporaryStateService.clearListTempState();

    // 3. Query all saved records to check completion or find next unsaved machine
    final savedRecords = await MachineStorageService.getAllSavedRecords();
    final nextUnsaved = CalculatorEvaluator.getNextUnsavedMachineSeries(
        savedMachineName, savedRecords.keys.toSet());

    if (nextUnsaved != null) {
      // Auto-advance to next unsaved machine
      await _loadRecordForMachine(nextUnsaved);
      setState(() {
        _notificationMsg =
            'Machine "$savedMachineName" record saved! Advanced to next unsaved machine ($nextUnsaved).';
        _isErrorNotification = false;
      });
    } else {
      // All 26 machines have saved records
      setState(() {
        _loadedRecord = newItem;
        _hasUserEnteredInput = false;
        _notificationMsg =
            'Machine "$savedMachineName" record saved! All 26 machines have saved records!';
        _isErrorNotification = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final rawAvgVal = double.tryParse(_avgWeightBuffer.text.trim()) ?? 0.0;
    final convertedAvgVal = CalculatorEvaluator.convertAverageWeight(rawAvgVal);

    return Column(
      children: [
        // Content / Inputs Section (Scrollable)
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Notification Banner
                if (_notificationMsg != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: _isErrorNotification
                          ? const Color(0x33F43F5E)
                          : const Color(0x3310B981),
                      border: Border.all(
                        color: _isErrorNotification
                            ? Colors.redAccent
                            : Colors.tealAccent,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isErrorNotification
                              ? Icons.error_outline
                              : Icons.check_circle_outline,
                          color: _isErrorNotification
                              ? Colors.redAccent
                              : Colors.tealAccent,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _notificationMsg!,
                            style: TextStyle(
                              color: _isErrorNotification
                                  ? Colors.redAccent
                                  : Colors.tealAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Main Inputs Form Layout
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
                      // Machine Series Header & Shortcut '>' & DATA Buttons Row (Flexible Layout)
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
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
                                  const Text('MACHINE',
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
                                      onChanged: (val) async {
                                        if (val != null) {
                                          await _loadRecordForMachine(val);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),

                          // Machine Series '>' Shortcut Button
                          ElevatedButton(
                            onPressed: _handleNextMachineShortcut,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0284C7),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Row(
                              children: [
                                Text('NEXT',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10)),
                                SizedBox(width: 2),
                                Text('>',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 16)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),

                          // DATA Button
                          ElevatedButton.icon(
                            onPressed: _handleOpenSavedDataScreen,
                            icon: const Icon(Icons.storage_outlined,
                                size: 15, color: Colors.amberAccent),
                            label: const Text('DATA',
                                style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 11,
                                    color: Colors.amberAccent)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E293B),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 12),
                              side: const BorderSide(
                                  color: Colors.amberAccent, width: 1.2),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Saved Record / Unsaved Temp Input Indicator Banner
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: _hasUserEnteredInput
                              ? const Color(0x22D97706)
                              : _loadedRecord != null
                                  ? const Color(0x2210B981)
                                  : const Color(0x11FFFFFF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _hasUserEnteredInput
                                  ? Icons.edit_note
                                  : _loadedRecord != null
                                      ? Icons.save_outlined
                                      : Icons.info_outline,
                              size: 15,
                              color: _hasUserEnteredInput
                                  ? Colors.amberAccent
                                  : _loadedRecord != null
                                      ? Colors.tealAccent
                                      : Colors.white54,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _hasUserEnteredInput
                                    ? 'Unsaved Draft Restored for $_selectedMachineSeries'
                                    : _loadedRecord != null
                                        ? 'Saved Profile Loaded for $_selectedMachineSeries'
                                        : 'No saved profile for $_selectedMachineSeries (Clean input)',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: _hasUserEnteredInput
                                      ? Colors.amberAccent
                                      : _loadedRecord != null
                                          ? Colors.tealAccent
                                          : Colors.white54,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // AVG Weight Input Box (Step 1)
                      _buildSelectableInputBox(
                        label: '1. AVG WEIGHT (3-digit e.g. 166)',
                        subtitle:
                            'Converted: $convertedAvgVal (Rule: 166 -> 0.00166)',
                        controller: _avgWeightBuffer,
                        field: ListActiveField.avgWeight,
                      ),

                      const SizedBox(height: 6),

                      // Previous Good & Previous Rejection Inputs Grid (Steps 2 & 3)
                      Row(
                        children: [
                          Expanded(
                            child: _buildSelectableInputBox(
                              label: '2. PREVIOUS GOOD',
                              controller: _prevGoodBuffer,
                              field: ListActiveField.previousGood,
                              hint: '0',
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _buildSelectableInputBox(
                              label: '3. PREVIOUS REJECTION',
                              controller: _prevRejBuffer,
                              field: ListActiveField.previousRejection,
                              hint: '0',
                            ),
                          ),
                        ],
                      ),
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
                        Border.all(color: const Color(0xFF06B6D4), width: 1.5),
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
                                color: Color(0xFF06B6D4)),
                          ),
                          Text(
                            _activeField == ListActiveField.previousRejection
                                ? 'Press ✓ to SAVE'
                                : 'Press ✓ for NEXT step',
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
          onOperatorPlus: () => _handleOperator('+'),
          onEnterCalculate: _handleEnterCalculate,
          onCheckmark: _handleCheckmarkFlow,
          onBackspace: _handleKeypadBackspace,
          onClear: _handleKeypadClear,
        ),
      ],
    );
  }

  Widget _buildSelectableInputBox({
    required String label,
    required TextEditingController controller,
    required ListActiveField field,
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
          color: isFocused ? const Color(0x2206B6D4) : const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color:
                isFocused ? const Color(0xFF06B6D4) : const Color(0xFF263352),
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
                      color:
                          isFocused ? const Color(0xFF06B6D4) : Colors.white70,
                    ),
                  ),
                ),
                if (isFocused)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: const BoxDecoration(
                      color: Color(0xFF06B6D4),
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
                      const TextStyle(fontSize: 10, color: Colors.cyanAccent)),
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
