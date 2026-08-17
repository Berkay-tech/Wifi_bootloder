import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ble_service.dart';
import '../providers/app_providers.dart';

// Assuming you have a Riverpod provider for BleService like this:
// final bleServiceProvider = Provider((ref) => BleService(ref));

void showBleScanDialog(BuildContext context, WidgetRef ref) {
  // Start scanning
  FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Scan for Devices'),
        content: SizedBox(
          width: double.maxFinite,
          child: StreamBuilder<List<ScanResult>>(
            stream: FlutterBluePlus.scanResults,
            initialData: const [],
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Text('Error: \${snapshot.error}');
              }

              final results = snapshot.data ?? [];

              // Filter devices with empty names
              final filteredResults = results
                  .where((r) => r.device.advName.isNotEmpty || r.device.platformName.isNotEmpty)
                  .toList();

              if (filteredResults.isEmpty) {
                return const Center(child: Text('No devices found yet...'));
              }

              return ListView.builder(
                shrinkWrap: true,
                itemCount: filteredResults.length,
                itemBuilder: (context, index) {
                  final result = filteredResults[index];
                  final deviceName = result.device.advName.isNotEmpty
                      ? result.device.advName
                      : result.device.platformName;

                  return ListTile(
                    title: Text(deviceName),
                    subtitle: Text(result.device.remoteId.toString()),
                    trailing: Text('\${result.rssi} dBm'),
                    onTap: () async {
                      // Stop scanning
                      FlutterBluePlus.stopScan();

                      // Close the dialog
                      Navigator.of(context).pop();

                      // Optional: Show connection loading indicator
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Connecting to \$deviceName...')),
                      );

                      // Connect via the BleService
                      // TODO: Ensure you pass the correct provider here
                      final bleService = ref.read(bleServiceProvider);
                      await bleService.connectToDevice(result.device);

                      // Example of updating UI state:
                      ref.read(connectedDeviceNameProvider.notifier).state = deviceName;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Connected to \$deviceName')),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              FlutterBluePlus.stopScan();
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
        ],
      );
    },
  ).then((_) {
    // Ensure we stop scanning when the dialog is dismissed by tapping outside
    FlutterBluePlus.stopScan();
  });
}
