import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import 'scan_dialog.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataValuesNotifierProvider);
    final connectedDevice = ref.watch(connectedDeviceNameProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F7), // Off-white background
      appBar: AppBar(
        title: Text(connectedDevice ?? 'Not Connected'),
        backgroundColor: const Color(0xFF0F6E3B), // Dark green theme
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.bluetooth),
            onPressed: () {
              showBleScanDialog(context, ref);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Bar: Speed & Vacuum
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard("Speed", "\${data.speed.toStringAsFixed(2)} Km/sa"),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildMetricCard("Vacuum", "\${data.vacuum.toStringAsFixed(0)} mBar"),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Battery & Area
              Center(
                child: Text(
                  "\${data.batteryVoltage.toStringAsFixed(1)} Volt",
                  style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  "\${data.plantedArea.toStringAsFixed(4)} \${data.plantedAreaUnit}",
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 24),

              // Microgranule & Fertilizer
              Row(
                children: [
                  Expanded(
                    child: _buildValueColumn("Mikrogranül", "2.000 Kg/Ha"), // Mock value as per screenshot
                  ),
                  Expanded(
                    child: _buildValueColumn("Gübre", "\${data.fertilizerPerArea.toStringAsFixed(3)} Kg/Ha"),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Units (Visual bars 1 to 6)
              SizedBox(
                height: 200,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(6, (index) {
                    return _buildUnitBar(index + 1, data.unitFlows[index], data.unitRowSpacings[index]);
                  }),
                ),
              ),

              const SizedBox(height: 32),

              // Bottom stats
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Dekara Düşen Adet: \${data.avgSeedsPerM2.toInt()}",
                    style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Ortalama Sıra Üstü Mesafe: \${data.avgRowSpacing.toStringAsFixed(1)} cm",
                    style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade400,
        border: Border.all(color: Colors.black),
      ),
      child: Center(
        child: Text(
          value,
          style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildValueColumn(String title, String value) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildUnitBar(int unitNumber, int flow, double spacing) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text("\$flow mA", style: const TextStyle(color: Colors.blue, fontSize: 10)),
        const SizedBox(height: 4),
        Container(
          width: 30,
          height: 100,
          color: Colors.green.shade700,
          child: Center(
            child: Text(
              unitNumber.toString(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text("\${spacing.toStringAsFixed(1)} cm", style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
