import 'package:flutter/material.dart';
import '../../services/settings_service.dart';

class RejectionOptionsScreen extends StatefulWidget {
  const RejectionOptionsScreen({super.key});

  @override
  State<RejectionOptionsScreen> createState() => _RejectionOptionsScreenState();
}

class _RejectionOptionsScreenState extends State<RejectionOptionsScreen> {
  void _showAddOptionDialog() {
    final controller = TextEditingController();
    String? errorText;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Rejection Option', style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Option Value (kg):'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      hintText: 'e.g. 5.5',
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
                    final err = await SettingsService.instance.addRejectionOption(controller.text);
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
        final options = SettingsService.instance.rejectionOptions;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Rejection Options', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddOptionDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Option'),
          ),
          body: options.isEmpty
              ? const Center(child: Text('No rejection options configured.'))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  itemCount: options.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final opt = options[index];
                    final isCstm = opt.toUpperCase() == 'CSTM';

                    return ListTile(
                      title: Text(
                        opt,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      trailing: isCstm
                          ? const Chip(
                              label: Text('Permanent', style: TextStyle(fontSize: 10)),
                            )
                          : IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              tooltip: 'Remove Option',
                              onPressed: () {
                                SettingsService.instance.removeRejectionOption(opt);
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
