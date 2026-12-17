import 'package:flutter/material.dart';
import 'package:weight/models/machine_list_item.dart';
import 'package:weight/services/calculator_evaluator.dart';
import 'package:weight/services/machine_storage_service.dart';
import 'package:weight/widgets/edit_machine_dialog.dart';

class SavedDataScreen extends StatefulWidget {
  const SavedDataScreen({super.key});

  @override
  State<SavedDataScreen> createState() => _SavedDataScreenState();
}

class _SavedDataScreenState extends State<SavedDataScreen> {
  List<MachineListItem> _savedRecords = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedRecords();
  }

  Future<void> _loadSavedRecords() async {
    setState(() => _isLoading = true);

    final map = await MachineStorageService.getAllSavedRecords();
    final List<MachineListItem> list = map.values.toList();

    // Sort machine cards in standard machine series order (A1..M2)
    list.sort((a, b) {
      final idxA = CalculatorEvaluator.machineSeriesList
          .indexOf(a.machineSeries.toUpperCase());
      final idxB = CalculatorEvaluator.machineSeriesList
          .indexOf(b.machineSeries.toUpperCase());

      if (idxA != -1 && idxB != -1) {
        return idxA.compareTo(idxB);
      }
      return a.machineSeries.compareTo(b.machineSeries);
    });

    if (!mounted) return;
    setState(() {
      _savedRecords = list;
      _isLoading = false;
    });
  }

  // Single Delete Confirmation
  Future<void> _confirmDeleteSingle(MachineListItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131B2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.redAccent),
        ),
        title: const Text(
          'Delete Machine Data?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete the saved data for Machine ${item.machineSeries}?',
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child:
                const Text('CANCEL', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('DELETE',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await MachineStorageService.deleteRecord(item.machineSeries);
      await _loadSavedRecords();
    }
  }

  // Delete All Confirmation
  Future<void> _confirmDeleteAll() async {
    if (_savedRecords.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131B2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.redAccent),
        ),
        title: const Text(
          'Delete All Data?',
          style:
              TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'This will permanently delete all saved machine information. This action cannot be undone.',
          style: TextStyle(color: Colors.white70, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child:
                const Text('CANCEL', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('DELETE ALL',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      for (final item in _savedRecords) {
        await MachineStorageService.deleteRecord(item.machineSeries);
      }
      await _loadSavedRecords();
    }
  }

  // Open Edit Dialog
  Future<void> _handleEditRecord(MachineListItem item) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (ctx) => EditMachineDialog(item: item),
    );

    if (updated == true) {
      await _loadSavedRecords();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF131B2E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Saved Data',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          if (_savedRecords.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: TextButton.icon(
                onPressed: _confirmDeleteAll,
                icon: const Icon(Icons.delete_sweep_outlined,
                    size: 18, color: Colors.redAccent),
                label: const Text(
                  'DELETE ALL',
                  style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 11),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF0284C7)))
            : _savedRecords.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(12.0),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _savedRecords.length,
                    itemBuilder: (context, index) {
                      final item = _savedRecords[index];
                      return _buildMachineCard(item);
                    },
                  ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24.0),
        margin: const EdgeInsets.symmetric(horizontal: 20.0),
        decoration: BoxDecoration(
          color: const Color(0xFF131B2E),
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: const Color(0xFF263352)),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inventory_2_outlined, size: 54, color: Colors.white38),
            SizedBox(height: 12),
            Text(
              'No saved machine data',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            SizedBox(height: 6),
            Text(
              'Add data from the List screen to see it here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMachineCard(MachineListItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        color: const Color(0xFF131B2E),
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: const Color(0xFF263352)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Title Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0284C7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.machineSeries,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('MACHINE PROFILE',
                        style: TextStyle(
                            fontSize: 10,
                            color: Colors.white38,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
                const Icon(Icons.more_vert, size: 18, color: Colors.white38),
              ],
            ),
            const Divider(color: Color(0xFF263352), height: 20),

            // Metrics Data Rows
            _buildDataRow('AVG Weight', '${item.rawAvgWeight.toInt()}'),
            _buildDataRow('Converted AVG', '${item.convertedAvgWeight}',
                isHighlight: true),
            _buildDataRow('Previous Good', _formatNum(item.previousGood)),
            _buildDataRow(
                'Previous Rejection', _formatNum(item.previousRejection)),

            const Divider(color: Color(0xFF263352), height: 20),

            // Card Actions Row: EDIT / DELETE
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _handleEditRecord(item),
                    icon: const Icon(Icons.edit_outlined,
                        size: 16, color: Color(0xFF38BDF8)),
                    label: const Text('EDIT',
                        style: TextStyle(
                            color: Color(0xFF38BDF8),
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF0284C7)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmDeleteSingle(item),
                    icon: const Icon(Icons.delete_outline,
                        size: 16, color: Colors.redAccent),
                    label: const Text('DELETE',
                        style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0x66F43F5E)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isHighlight ? Colors.cyanAccent : Colors.white,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  // Truncate calculated numbers to whole integers (1234.78 -> 1234)
  String _formatNum(double val) {
    return val.truncate().toString();
  }
}
