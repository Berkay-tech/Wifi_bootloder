import 'calibration_screen.dart';
import 'settings_screen.dart';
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

  void updateData(DataValues newData) {
    state = newData;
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
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroImage(context),
                _buildTopMetricsSection(context, data),
                const SizedBox(height: 16),
                _buildAverages(context, data),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    "Seeder Units",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          _buildUnitsGrid(context, data, isTablet),
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      backgroundColor: Theme.of(context).primaryColor,
      expandedHeight: 120.0,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 16.0, bottom: 16.0),
        title: const Text(
          'Seeder Dashboard',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: Theme.of(context).primaryColor),
            Positioned(
              right: -50,
              top: -50,
              child: Opacity(
                opacity: 0.1,
                child: Icon(Icons.eco, size: 200, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.person, color: Colors.white),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildHeroImage(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(25),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
          image: const DecorationImage(
            image: AssetImage('assets/images/seeder_machine.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black.withAlpha(153),
                Colors.transparent,
              ],
            ),
          ),
          padding: const EdgeInsets.all(16.0),
          alignment: Alignment.bottomLeft,
          child: const Text(
            "Primary Planter - 12 Units",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopMetricsSection(BuildContext context, DataValues data) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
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
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4.0),
      padding: const EdgeInsets.all(16.0),
      width: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withAlpha(25),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Theme.of(context).primaryColor, size: 20),
              ),
              if (trailingIcon != null) Icon(trailingIcon, size: 16, color: Colors.grey.shade400),
            ],
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildAverages(BuildContext context, DataValues data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildAverageItem("Avg Spacing", "${data.avgRowSpacing} cm"),
            Container(width: 1, height: 40, color: Colors.white.withAlpha(76)),
            _buildAverageItem("Avg Seeds", "${data.avgSeedsPerM2} / m²"),
          ],
        ),
      ),
    );
  }

  Widget _buildAverageItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.white.withAlpha(204), fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _buildUnitsGrid(BuildContext context, DataValues data, bool isTablet) {
    int crossAxisCount = isTablet ? 6 : 2;

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: 0.85,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            bool hasError = data.unitErrors.length > index && data.unitErrors[index] != 0;
            double spacing = data.unitRowSpacings.length > index ? data.unitRowSpacings[index] : 0.0;

            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: hasError ? Colors.red.shade400 : Colors.transparent,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(13),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/seeder_unit.jpg',
                            fit: BoxFit.cover,
                          ),
                          if (hasError)
                            Container(
                              color: Colors.red.withAlpha(76),
                              child: const Center(
                                child: Icon(Icons.warning_amber_rounded, color: Colors.white, size: 32),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Unit ${index + 1}",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: hasError ? Colors.red.shade700 : Colors.black87
                              )
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.straighten, size: 12, color: Colors.grey.shade600),
                                const SizedBox(width: 4),
                                Text("$spacing cm", style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          childCount: 12,
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 20,
            offset: const Offset(0, -5),
          )
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBottomNavItem(context, Icons.settings, "Settings", true),
              _buildBottomNavItem(context, Icons.build, "Reset", false),
              _buildBottomNavItem(context, Icons.power_settings_new, "Standby", false, isDanger: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(BuildContext context, IconData icon, String label, bool isActive, {bool isDanger = false}) {
    Color itemColor;
    if (isDanger) {
      itemColor = Colors.orange.shade800;
    } else if (isActive) {
      itemColor = Theme.of(context).primaryColor;
    } else {
      itemColor = Colors.grey.shade500;
    }

    return InkWell(
      onTap: () {
        if (label == 'Settings') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
        } else if (label == 'Reset') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const CalibrationScreen()));
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: itemColor),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: itemColor,
              fontSize: 12,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

}
