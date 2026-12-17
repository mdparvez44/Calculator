import 'package:flutter/material.dart';
import '../../services/settings_service.dart';

class QcSettingsScreen extends StatefulWidget {
  const QcSettingsScreen({super.key});

  @override
  State<QcSettingsScreen> createState() => _QcSettingsScreenState();
}

class _QcSettingsScreenState extends State<QcSettingsScreen> {
  late TextEditingController _qcController;
  String? _errorText;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final currentVal = SettingsService.instance.qcConstant;
    final textVal = currentVal % 1 == 0 ? currentVal.toInt().toString() : currentVal.toString();
    _qcController = TextEditingController(text: textVal);
  }

  @override
  void dispose() {
    _qcController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final text = _qcController.text.trim();
    final val = double.tryParse(text);
    if (val == null || val <= 0) {
      setState(() {
        _errorText = 'Please enter a valid positive numeric value';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final err = await SettingsService.instance.updateQcConstant(val);
    if (!mounted) return;

    setState(() {
      _isSaving = false;
      _errorText = err;
    });

    if (err == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Q.C Constant updated to ${val % 1 == 0 ? val.toInt() : val} successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: SettingsService.instance,
      builder: (context, _) {
        final currentVal = SettingsService.instance.qcConstant;
        final formattedCurrent = currentVal % 1 == 0 ? currentVal.toInt().toString() : currentVal.toString();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Q.C Settings', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Q.C Constant',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Current Configured Value: $formattedCurrent',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _qcController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'New Q.C Constant',
                    hintText: 'e.g. 95, 100',
                    border: const OutlineInputBorder(),
                    errorText: _errorText,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isSaving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Save', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
