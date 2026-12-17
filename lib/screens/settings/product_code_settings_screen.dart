import 'package:flutter/material.dart';
import '../../services/settings_service.dart';
import '../../utils/constants.dart' as constants;

class ProductCodeSettingsScreen extends StatefulWidget {
  const ProductCodeSettingsScreen({super.key});

  @override
  State<ProductCodeSettingsScreen> createState() => _ProductCodeSettingsScreenState();
}

class _ProductCodeSettingsScreenState extends State<ProductCodeSettingsScreen> {
  void _showAddProductDialog() {
    final controller = TextEditingController();
    String? errorText;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Product Code', style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Product Code:'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: 'e.g. N53PM',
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
                    final err = await SettingsService.instance.addProductCode(controller.text);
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

  void _confirmDeleteProduct(String code) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Remove Product Code'),
          content: Text(
            'Are you sure you want to remove "$code"?\n\n'
            'This will remove it from future selections. '
            'Historical production records will NOT be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await SettingsService.instance.removeProductCode(code);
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
        final productCodes = SettingsService.instance.productCodes;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Product Code Settings', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddProductDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Product Code'),
          ),
          body: productCodes.isEmpty
              ? const Center(child: Text('No product codes configured.'))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  itemCount: productCodes.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final code = productCodes[index];
                    final isBold = constants.boldProductCodes.contains(code);

                    return ListTile(
                      title: Text(
                        code,
                        style: TextStyle(
                          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                          fontSize: 16,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        tooltip: 'Remove Product Code',
                        onPressed: () => _confirmDeleteProduct(code),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
