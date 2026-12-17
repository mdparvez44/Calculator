import 'package:flutter/material.dart';
import '../../services/settings_service.dart';

class MachineSettingsScreen extends StatefulWidget {
  const MachineSettingsScreen({super.key});

  @override
  State<MachineSettingsScreen> createState() => _MachineSettingsScreenState();
}

class _MachineSettingsScreenState extends State<MachineSettingsScreen> {
  void _showAddMachineDialog() {
    final controller = TextEditingController();
    String? errorText;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Machine', style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Machine Series:'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: 'e.g. M3',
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
                    final err = await SettingsService.instance.addMachine(controller.text);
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

  void _confirmDeleteMachine(String machineName) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Remove Machine'),
          content: Text(
            'Are you sure you want to remove "$machineName"?\n\n'
            'This will remove it from machine selection lists. '
            'Historical production records will NOT be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await SettingsService.instance.removeMachine(machineName);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Remove', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: SettingsService.instance,
      builder: (context, _) {
        final machines = SettingsService.instance.machines;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Machine Settings', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddMachineDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Machine'),
          ),
          body: machines.isEmpty
              ? const Center(child: Text('No machines configured.'))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  itemCount: machines.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final machine = machines[index];
                    return ListTile(
                      title: Text(
                        machine,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        tooltip: 'Remove Machine',
                        onPressed: () => _confirmDeleteMachine(machine),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
