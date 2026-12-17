import 'package:flutter/material.dart';
import 'package:weight/models/machine_list_item.dart';
import 'package:weight/services/calculator_evaluator.dart';
import 'package:weight/services/machine_storage_service.dart';

class EditMachineDialog extends StatefulWidget {
  final MachineListItem item;

  const EditMachineDialog({
    super.key,
    required this.item,
  });

  @override
  State<EditMachineDialog> createState() => _EditMachineDialogState();
}

class _EditMachineDialogState extends State<EditMachineDialog> {
  late String _selectedSeries;
  late TextEditingController _avgWeightController;
  late TextEditingController _prevGoodController;
  late TextEditingController _prevRejController;

  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _selectedSeries = widget.item.machineSeries;
    _avgWeightController = TextEditingController(
        text: widget.item.rawAvgWeight.toInt() == widget.item.rawAvgWeight
            ? widget.item.rawAvgWeight.toInt().toString()
            : widget.item.rawAvgWeight.toString());
    _prevGoodController = TextEditingController(
        text: widget.item.previousGood.toInt() == widget.item.previousGood
            ? widget.item.previousGood.toInt().toString()
            : widget.item.previousGood.toString());
    _prevRejController = TextEditingController(
        text: widget.item.previousRejection.toInt() ==
                widget.item.previousRejection
            ? widget.item.previousRejection.toInt().toString()
            : widget.item.previousRejection.toString());
  }

  @override
  void dispose() {
    _avgWeightController.dispose();
    _prevGoodController.dispose();
    _prevRejController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final targetSeries = _selectedSeries.trim().toUpperCase();
    final originalSeries = widget.item.machineSeries.trim().toUpperCase();

    // Check duplicate machine series
    if (targetSeries != originalSeries) {
      final existing =
          await MachineStorageService.getRecordForMachine(targetSeries);
      if (existing != null) {
        setState(() {
          _errorMsg =
              'Machine $targetSeries already has saved data. Please choose another machine.';
        });
        return;
      }
    }

    final rawAvg = double.tryParse(_avgWeightController.text.trim());
    if (rawAvg == null || rawAvg <= 0) {
      setState(() {
        _errorMsg =
            'AVG Weight must be entered as a positive number (e.g. 166).';
      });
      return;
    }

    final prevGood = double.tryParse(_prevGoodController.text.trim());
    if (prevGood == null || prevGood < 0) {
      setState(() {
        _errorMsg = 'Previous Good must be a valid number.';
      });
      return;
    }

    final prevRej = double.tryParse(_prevRejController.text.trim());
    if (prevRej == null || prevRej < 0) {
      setState(() {
        _errorMsg = 'Previous Rejection must be a valid number.';
      });
      return;
    }

    final convertedAvg = CalculatorEvaluator.convertAverageWeight(rawAvg);

    // Delete old key if series changed
    if (targetSeries != originalSeries) {
      await MachineStorageService.deleteRecord(originalSeries);
    }

    final updatedItem = MachineListItem(
      machineSeries: targetSeries,
      rawAvgWeight: rawAvg,
      convertedAvgWeight: convertedAvg,
      previousGood: prevGood,
      previousRejection: prevRej,
    );

    await MachineStorageService.saveMachineRecord(updatedItem);

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rawAvgVal = double.tryParse(_avgWeightController.text.trim()) ?? 0.0;
    final convertedAvgVal = CalculatorEvaluator.convertAverageWeight(rawAvgVal);

    return Dialog(
      backgroundColor: const Color(0xFF131B2E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18.0),
        side: const BorderSide(color: Color(0xFF0284C7), width: 1.5),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Dialog Header
              Row(
                children: [
                  const Icon(Icons.edit_note,
                      color: Color(0xFF38BDF8), size: 24),
                  const SizedBox(width: 8),
                  Text(
                    'Edit Machine ${widget.item.machineSeries}',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ],
              ),
              const Divider(color: Color(0xFF263352), height: 20),

              // Error Banner
              if (_errorMsg != null)
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0x33F43F5E),
                    border: Border.all(color: Colors.redAccent),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _errorMsg!,
                    style: const TextStyle(
                        fontSize: 12,
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold),
                  ),
                ),

              // Machine Series Selector
              const Text('MACHINE SERIES',
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.white54,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF182238),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF263352)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedSeries,
                    isExpanded: true,
                    dropdownColor: const Color(0xFF182238),
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.cyanAccent),
                    items: CalculatorEvaluator.machineSeriesList.map((m) {
                      return DropdownMenuItem<String>(
                        value: m,
                        child: Text(m),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedSeries = val;
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // AVG Weight Input
              const Text('AVG WEIGHT (3-digit e.g. 166)',
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.white54,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              TextField(
                controller: _avgWeightController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF182238),
                  helperText: 'Converted AVG: $convertedAvgVal',
                  helperStyle:
                      const TextStyle(color: Colors.cyanAccent, fontSize: 11),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF263352))),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF38BDF8))),
                ),
              ),
              const SizedBox(height: 12),

              // Previous Good Input
              const Text('PREVIOUS GOOD',
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.white54,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              TextField(
                controller: _prevGoodController,
                keyboardType: TextInputType.number,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF182238),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF263352))),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF38BDF8))),
                ),
              ),
              const SizedBox(height: 12),

              // Previous Rejection Input
              const Text('PREVIOUS REJECTION',
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.white54,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              TextField(
                controller: _prevRejController,
                keyboardType: TextInputType.number,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF182238),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF263352))),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF38BDF8))),
                ),
              ),
              const SizedBox(height: 20),

              // Action Buttons Row: CANCEL / SAVE
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF263352)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('CANCEL',
                          style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0284C7),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('SAVE',
                          style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
