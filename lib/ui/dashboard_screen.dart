import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/data_values.dart';

class DataValuesNotifier extends Notifier<DataValues> {
  @override
  DataValues build() {
    return DataValues(
      speed: 8.5,
      plantedArea: 12.4,
      plantedAreaUnit: "Ha",
      avgRowSpacing: 15.0,
      avgSeedsPerM2: 25.0,
      totalPlantedArea: 120.0,
      parcel1: 0, parcel2: 0, parcel3: 0, parcel4: 0, parcel5: 0,
      vacuum: -45.0,
      fertilizerPerArea: 10.0,
      unitFlows: List.generate(12, (index) => 1.0),
      unitRowSpacings: List.generate(12, (index) => 15.0 + (index % 2)),
      unitErrors: List.generate(12, (index) => (index == 3) ? 1 : 0), // Mock error on unit 4
      soundState: 1,
      totalDistance: 1500.0,
      distance: 12.0,
      totalWorkTime: 3600.0,
      workTime: 120.0,
      batteryVoltage: 12.4,
    );
  }
}

final dataProvider = NotifierProvider<DataValuesNotifier, DataValues>(() {
  return DataValuesNotifier();
});

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataProvider);
    final isTablet = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seeder Dashboard'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Top Section (Key Metrics Summary)
          _buildTopMetricsSection(context, data),

          // Overall Averages
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Avg Spacing: ${data.avgRowSpacing} cm",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  "Avg Seeds: ${data.avgSeedsPerM2} / m²",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),

          const Divider(),

          // Middle Section (Seeder Units Grid)
          Expanded(
            child: _buildUnitsGrid(context, data, isTablet),
          ),
        ],
      ),

      // Bottom Bar / Navigation
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildTopMetricsSection(BuildContext context, DataValues data) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          _buildMetricCard(context, "Speed", "${data.speed} Km/h", Icons.speed),
          _buildMetricCard(context, "Area", "${data.plantedArea} ${data.plantedAreaUnit}", Icons.map, trailingIcon: Icons.language),
          _buildMetricCard(context, "Vacuum", "${data.vacuum} mBar", Icons.air),
          _buildMetricCard(context, "Battery", "${data.batteryVoltage} V", Icons.battery_charging_full),
        ],
      ),
    );
  }

  Widget _buildMetricCard(BuildContext context, String title, String value, IconData icon, {IconData? trailingIcon}) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        width: 160,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: Colors.blueGrey),
                if (trailingIcon != null) Icon(trailingIcon, size: 16, color: Colors.grey),
              ],
            ),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitsGrid(BuildContext context, DataValues data, bool isTablet) {
    int crossAxisCount = isTablet ? 6 : 2;

    return GridView.builder(
      padding: const EdgeInsets.all(8.0),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 1.2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: 12,
      itemBuilder: (context, index) {
        bool hasError = data.unitErrors.length > index && data.unitErrors[index] != 0;
        double spacing = data.unitRowSpacings.length > index ? data.unitRowSpacings[index] : 0.0;

        return Card(
          color: hasError ? Colors.red.shade50 : Colors.white,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: hasError ? Colors.red : Colors.grey.shade300, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                hasError ? Icons.warning_amber_rounded : Icons.agriculture,
                color: hasError ? Colors.red : Colors.green.shade700,
                size: 32,
              ),
              const SizedBox(height: 8),
              Text("Unit ${index + 1}", style: const TextStyle(fontWeight: FontWeight.bold)),
              Text("$spacing cm", style: TextStyle(color: hasError ? Colors.red.shade700 : Colors.black87)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return BottomAppBar(
      color: Colors.white,
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.settings),
              label: const Text("Settings"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey.shade50),
            ),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.refresh),
              label: const Text("Reset"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey.shade50),
            ),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.power_settings_new),
              label: const Text("Standby"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade100,
                foregroundColor: Colors.orange.shade900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
