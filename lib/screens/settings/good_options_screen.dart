import 'package:flutter/material.dart';
import '../../services/settings_service.dart';

class GoodOptionsScreen extends StatefulWidget {
  const GoodOptionsScreen({super.key});

  @override
  State<GoodOptionsScreen> createState() => _GoodOptionsScreenState();
}

class _GoodOptionsScreenState extends State<GoodOptionsScreen> {
  void _showAddOptionDialog() {
    final controller = TextEditingController();
    String? errorText;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Good Option', style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Option Subtraction Value (kg):'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      hintText: 'e.g. 0.2, 0.5, 1',
                      border: const OutlineInputBorder(),
                      errorText: errorText,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final err = await SettingsService.instance.addGoodOption(controller.text);
                    if (err != null) {
                      setDialogState(() {
                        errorText = err;
                      });
                    } else {
                      if (ctx.mounted) Navigator.pop(ctx);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: SettingsService.instance,
      builder: (context, _) {
        final options = SettingsService.instance.goodOptions;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Good Options', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddOptionDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Option'),
          ),
          body: options.isEmpty
              ? const Center(child: Text('No good options configured.'))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  itemCount: options.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final opt = options[index];
                    return CheckboxListTile(
                      value: opt.isEnabled,
                      title: Text(
                        opt.value,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      onChanged: (bool? val) {
                        if (val != null) {
                          SettingsService.instance.toggleGoodOption(opt.value, val);
                        }
                      },
                      secondary: opt.isPermanent
                          ? const Chip(
                              label: Text('Permanent', style: TextStyle(fontSize: 10)),
                            )
                          : IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              tooltip: 'Remove Option',
                              onPressed: () {
                                SettingsService.instance.removeGoodOption(opt.value);
                              },
                            ),
                    );
                  },
                ),
        );
      },
    );
  }
}
