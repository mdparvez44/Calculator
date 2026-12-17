import 'package:flutter/material.dart';
import 'package:weight/widgets/app_top_nav_bar.dart';
import 'list_screen.dart';
import 'running_bin_screen.dart';
import 'fresh_bin_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  NavOption _selectedNavOption = NavOption.list;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF131B2E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          tooltip: "Back to ET Calculator",
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Weight Calculator",
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          child: Column(
            children: [
              // Top Navigation Bar (List, Running, Fresh)
              AppTopNavBar(
                selectedOption: _selectedNavOption,
                onOptionSelected: (option) {
                  setState(() {
                    _selectedNavOption = option;
                  });
                },
              ),
              const SizedBox(height: 10),

              // Main Screen View Body
              Expanded(
                child: _buildBodyContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBodyContent() {
    switch (_selectedNavOption) {
      case NavOption.list:
        return const ListScreen();
      case NavOption.running:
        return const RunningBinScreen();
      case NavOption.fresh:
        return const FreshBinScreen();
    }
  }
}
