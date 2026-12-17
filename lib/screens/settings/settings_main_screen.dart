import 'package:flutter/material.dart';
import 'machine_settings_screen.dart';
import 'product_code_settings_screen.dart';
import 'plant_settings_screen.dart';
import 'good_options_screen.dart';
import 'rejection_options_screen.dart';
import 'qc_settings_screen.dart';

class SettingsMainScreen extends StatelessWidget {
  const SettingsMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('⚙ ', style: TextStyle(fontSize: 20)),
            Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        elevation: 2,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        children: [
          _buildMenuItem(
            context,
            title: 'Machine',
            icon: Icons.precision_manufacturing,
            color: Colors.indigo,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MachineSettingsScreen()),
            ),
          ),
          _buildMenuItem(
            context,
            title: 'Product Code',
            icon: Icons.qr_code,
            color: Colors.teal,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProductCodeSettingsScreen()),
            ),
          ),
          _buildMenuItem(
            context,
            title: 'Plant',
            icon: Icons.business,
            color: Colors.amber.shade800,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PlantSettingsScreen()),
            ),
          ),
          const Divider(height: 24),
          _buildMenuItem(
            context,
            title: 'Good Options',
            icon: Icons.thumb_up_outlined,
            color: Colors.green,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GoodOptionsScreen()),
            ),
          ),
          _buildMenuItem(
            context,
            title: 'Rejection Options',
            icon: Icons.thumb_down_outlined,
            color: Colors.redAccent,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RejectionOptionsScreen()),
            ),
          ),
          _buildMenuItem(
            context,
            title: 'Q.C',
            icon: Icons.science_outlined,
            color: Colors.blueAccent,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QcSettingsScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1.5,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
