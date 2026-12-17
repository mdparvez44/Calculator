import 'package:flutter/material.dart';
import '../../services/settings_service.dart';

class PlantSettingsScreen extends StatefulWidget {
  const PlantSettingsScreen({super.key});

  @override
  State<PlantSettingsScreen> createState() => _PlantSettingsScreenState();
}

class _PlantSettingsScreenState extends State<PlantSettingsScreen> {
  void _showAddPlantDialog() {
    final controller = TextEditingController();
    String? errorText;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Plant', style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Plant Name / Identifier:'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: 'e.g. H',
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
                    final err = await SettingsService.instance.addPlant(controller.text);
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

  void _confirmDeletePlant(String plant) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Remove Plant'),
          content: Text(
            'Are you sure you want to remove "$plant"?\n\n'
            'This will remove it from Plant selection UI. '
            'Historical database records will NOT be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await SettingsService.instance.removePlant(plant);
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
        final plants = SettingsService.instance.plants;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Plant Settings', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddPlantDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Plant'),
          ),
          body: plants.isEmpty
              ? const Center(child: Text('No plants configured.'))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  itemCount: plants.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final plant = plants[index];
                    return ListTile(
                      title: Text(
                        plant,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        tooltip: 'Remove Plant',
                        onPressed: () => _confirmDeletePlant(plant),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
