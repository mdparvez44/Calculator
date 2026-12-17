import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../database/database.dart';
import '../services/whatsapp_report_service.dart';
import '../utils/constants.dart';
import '../widgets/report_navigation.dart';
import 'daily.dart';
import 'gross.dart';

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  List<Map<String, dynamic>> productData = [];
  List<Map<String, dynamic>> plantData = [];

  double totalTestedGross = 0;
  double totalRejectGross = 0;

  // Added zoom state
  double userZoom = 1.0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void _openWhatsAppReportFlow() {
    final reworkController = TextEditingController();

    _showWhatsAppInputDialog(
      selectedShift: "First",
      reworkController: reworkController,
    );
  }

  void _showWhatsAppInputDialog({
    String selectedShift = "First",
    required TextEditingController reworkController,
  }) {
    String currentShift = selectedShift;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.share, color: Colors.green),
                  SizedBox(width: 8),
                  Text("WhatsApp Report Details"),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Select Shift:",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: ["First", "Second", "Night"].map((shift) {
                        bool isSelected = currentShift == shift;
                        return Expanded(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 2.0),
                            child: ChoiceChip(
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  shift,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: Colors.green.shade800,
                              backgroundColor: Colors.grey.shade200,
                              onSelected: (selected) {
                                if (selected) {
                                  setDialogState(() {
                                    currentShift = shift;
                                  });
                                }
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: reworkController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: "Rework",
                        hintText: "Enter Rework details...",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade800,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);

                    double overallRejectPercentage = totalTestedGross == 0
                        ? 0
                        : truncateTo2(
                            (totalRejectGross / totalTestedGross) * 100);

                    String formattedMessage =
                        WhatsAppReportService.generateReportMessage(
                      date: DateTime.now(),
                      shiftName: currentShift,
                      totalTestedGross: totalTestedGross,
                      overallRejectPercentage: overallRejectPercentage,
                      productData: productData,
                      plantData: plantData,
                      reworkInput: reworkController.text,
                    );

                    _showWhatsAppPreviewDialog(
                      formattedMessage: formattedMessage,
                      selectedShift: currentShift,
                      reworkController: reworkController,
                    );
                  },
                  child: const Text("Generate WhatsApp Report"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showWhatsAppPreviewDialog({
    required String formattedMessage,
    required String selectedShift,
    required TextEditingController reworkController,
  }) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.preview, color: Colors.blue),
              SizedBox(width: 8),
              Text("Report Preview"),
            ],
          ),
          content: Container(
            width: double.maxFinite,
            constraints: const BoxConstraints(maxHeight: 400),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xfff5f5f5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.black26),
            ),
            child: SingleChildScrollView(
              child: SelectableText(
                formattedMessage,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _showWhatsAppInputDialog(
                  selectedShift: selectedShift,
                  reworkController: reworkController,
                );
              },
              child: const Text("Back"),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.copy, size: 18),
              label: const Text("Copy"),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: formattedMessage));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Report copied to clipboard."),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade800,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.send, size: 18),
              label: const Text("Share to WhatsApp"),
              onPressed: () {
                Share.share(formattedMessage);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> loadData() async {
    final plant = await DatabaseHelper.instance.getPlantRecord();
    Map<String, Map<String, dynamic>> productMap = {};

    for (var item in plant) {
      String productCode = item["productCode"].toString();
      if (item["plant"] == "TTK") productCode = "(TTK) $productCode";

      double testedGross = truncateTo2(
        ((item["totalTested"] ?? 0) as num).toDouble() / 144,
      );
      double rejectGross = truncateTo2(
        ((item["totalReject"] ?? 0) as num).toDouble() / 144,
      );
      double qaGross = truncateTo2(
        ((item["totalQA"] ?? item["totalQ.C"] ?? 0) as num).toDouble() / 144,
      );

      if (!productMap.containsKey(productCode)) {
        productMap[productCode] = {
          "productCode": productCode,
          "testedGross": 0.0,
          "rejectGross": 0.0,
          "Q.C Gross": 0.0,
        };
      }
      productMap[productCode]!["testedGross"] += testedGross;
      productMap[productCode]!["rejectGross"] += rejectGross;
      productMap[productCode]!["Q.C Gross"] += qaGross;
    }

    productData = productMap.values.toList();
    double rejectTotal = 0;

    for (var row in productData) {
      rejectTotal += (row["rejectGross"] as num).toDouble();
    }

    final dailyReportData = await DatabaseHelper.instance.getDailyReport();
    double dailyTested = 0;
    for (var item in dailyReportData) {
      dailyTested +=
          (double.tryParse(item["totalTested"]?.toString() ?? "0") ?? 0) / 144;
    }

    if (!mounted) return;
    setState(() {
      plantData = plant;
      totalTestedGross = truncateTo2(dailyTested);
      totalRejectGross = truncateTo2(rejectTotal);
    });
  }

  Widget tableTitle(String title, IconData icon, double scale) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10 * scale),
      child: Row(
        children: [
          Icon(icon, size: 24 * scale),
          SizedBox(width: 8 * scale),
          Text(
            title,
            style: TextStyle(fontSize: 18 * scale, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget buildProductTable(double scale) {
    return Card(
      elevation: 4,
      margin: EdgeInsets.all(10 * scale),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12 * scale),
      ),
      child: Padding(
        padding: EdgeInsets.all(12 * scale),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            tableTitle("Product Record", Icons.inventory_2, scale),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                border: TableBorder.all(color: Colors.black12),
                columnSpacing: 16 * scale,
                horizontalMargin: 10 * scale,
                headingTextStyle: TextStyle(
                  fontSize: 13 * scale,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                dataTextStyle: TextStyle(
                  fontSize: 12 * scale,
                  color: Colors.black,
                ),
                columns: const [
                  DataColumn(label: Text("P.Code")),
                  DataColumn(label: Text("Reject Gross")),
                  DataColumn(label: Text("Q.C Gross")),
                  DataColumn(label: Text("Tested Gross")),
                  DataColumn(label: Text("Reject %")),
                ],
                rows: productData.map((item) {
                  double tested = item["testedGross"];
                  double reject = item["rejectGross"];
                  double qaGross = item["Q.C Gross"];
                  double percentage =
                      tested == 0 ? 0 : truncateTo2((reject / tested) * 100);

                  return DataRow(
                    cells: [
                      DataCell(Text(item["productCode"].toString())),
                      DataCell(Text(formatTruncated2(reject))),
                      DataCell(Text(formatTruncated2(qaGross))),
                      DataCell(Text(formatTruncated2(tested))),
                      DataCell(Text("${formatTruncated2(percentage)}%")),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPlantTable(double scale) {
    return Card(
      elevation: 4,
      margin: EdgeInsets.all(10 * scale),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12 * scale),
      ),
      child: Padding(
        padding: EdgeInsets.all(12 * scale),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            tableTitle("Plant Record", Icons.factory, scale),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                border: TableBorder.all(color: Colors.black12),
                columnSpacing: 16 * scale,
                horizontalMargin: 10 * scale,
                headingTextStyle: TextStyle(
                  fontSize: 13 * scale,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                dataTextStyle: TextStyle(
                  fontSize: 12 * scale,
                  color: Colors.black,
                ),
                columns: const [
                  DataColumn(label: Text("Plant")),
                  DataColumn(label: Text("P.Code")),
                  DataColumn(label: Text("Tested Gross")),
                  DataColumn(label: Text("Reject Gross")),
                  DataColumn(label: Text("Reject %")),
                ],
                rows: plantData.map((item) {
                  double tested = truncateTo2(
                    ((item["totalTested"] ?? 0) as num).toDouble() / 144,
                  );
                  double reject = truncateTo2(
                    ((item["totalReject"] ?? 0) as num).toDouble() / 144,
                  );
                  double percentage =
                      tested == 0 ? 0 : truncateTo2((reject / tested) * 100);

                  return DataRow(
                    cells: [
                      DataCell(Text(item["plant"].toString())),
                      DataCell(Text(item["productCode"].toString())),
                      DataCell(Text(formatTruncated2(tested))),
                      DataCell(Text(formatTruncated2(reject))),
                      DataCell(Text("${formatTruncated2(percentage)}%")),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Apply userZoom to the screen scaling
    double scale =
        (MediaQuery.of(context).size.width / 375).clamp(0.7, 1.3) * userZoom;
    double overallRejectPercentage = totalTestedGross == 0
        ? 0
        : truncateTo2((totalRejectGross / totalTestedGross) * 100);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Production Record",
          style: TextStyle(fontSize: 20 * scale),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.share,
                size: 22 * scale, color: Colors.green.shade400),
            tooltip: "WhatsApp Report",
            onPressed: _openWhatsAppReportFlow,
          ),
          IconButton(
            icon: Icon(Icons.refresh, size: 24 * scale),
            onPressed: loadData,
          ),
        ],
      ),
      bottomNavigationBar: ReportNavigationBar(
        previousLabel: "Gross",
        nextLabel: "Daily Report",
        onPrevious: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const GrossScreen(),
            ),
          );
        },
        onNext: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const DailyReport(),
            ),
          );
        },
      ),
      // Zoom Controls
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: null,
            mini: true,
            backgroundColor: Colors.blueGrey,
            foregroundColor: Colors.white,
            onPressed: () => setState(() => userZoom += 0.15),
            child: const Icon(Icons.zoom_in),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: null,
            mini: true,
            backgroundColor: Colors.blueGrey,
            foregroundColor: Colors.white,
            onPressed: () => setState(() {
              if (userZoom > 0.5) userZoom -= 0.15;
            }),
            child: const Icon(Icons.zoom_out),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadData,
        child: ListView(
          children: [
            Card(
              elevation: 5,
              margin: EdgeInsets.all(12 * scale),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16 * scale),
              ),
              child: Padding(
                padding: EdgeInsets.all(16 * scale),
                child: Column(
                  children: [
                    Text(
                      "Overall Production",
                      style: TextStyle(
                        fontSize: 20 * scale,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10 * scale),
                    Text(
                      "Tested Gross : ${formatTruncated2(totalTestedGross)}",
                      style: TextStyle(fontSize: 15 * scale),
                    ),
                    SizedBox(height: 4 * scale),
                    Text(
                      "Reject Gross : ${formatTruncated2(totalRejectGross)}",
                      style: TextStyle(fontSize: 15 * scale),
                    ),
                    SizedBox(height: 4 * scale),
                    Text(
                      "Reject % : ${formatTruncated2(overallRejectPercentage)}%",
                      style: TextStyle(
                        fontSize: 15 * scale,
                        fontWeight: FontWeight.w600,
                        color: Colors.red.shade700,
                      ),
                    ),
                    SizedBox(height: 12 * scale),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade800,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10 * scale),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 16 * scale,
                          vertical: 8 * scale,
                        ),
                      ),
                      icon: Icon(Icons.share, size: 18 * scale),
                      label: Text(
                        "WhatsApp Report",
                        style: TextStyle(
                          fontSize: 14 * scale,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: _openWhatsAppReportFlow,
                    ),
                  ],
                ),
              ),
            ),
            buildProductTable(scale),
            buildPlantTable(scale),
            SizedBox(height: 20 * scale),
          ],
        ),
      ),
    );
  }
}
