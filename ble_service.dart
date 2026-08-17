import 'dart:async';
import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const String SERVICE_UUID = "6E400001-B5A3-F393-E0A9-E50E24DCCA9E";
const String RX_CHARACTERISTIC_UUID = "6E400003-B5A3-F393-E0A9-E50E24DCCA9E";
const String TX_CHARACTERISTIC_UUID = "6E400002-B5A3-F393-E0A9-E50E24DCCA9E";

class BleService {
  final Ref ref;
  BluetoothDevice? connectedDevice;
  BluetoothCharacteristic? txCharacteristic;
  BluetoothCharacteristic? rxCharacteristic;

  StreamSubscription? _connectionSubscription;
  StreamSubscription? _rxSubscription;

  StringBuffer _buffer = StringBuffer();

  BleService(this.ref);

  Future<void> connectToDevice(BluetoothDevice device) async {
    try {
      await device.connect();
      connectedDevice = device;

      // Discover services
      List<BluetoothService> services = await device.discoverServices();
      for (BluetoothService service in services) {
        if (service.uuid.toString().toUpperCase() == SERVICE_UUID.toUpperCase()) {
          for (BluetoothCharacteristic c in service.characteristics) {
            if (c.uuid.toString().toUpperCase() == RX_CHARACTERISTIC_UUID.toUpperCase()) {
              rxCharacteristic = c;
            } else if (c.uuid.toString().toUpperCase() == TX_CHARACTERISTIC_UUID.toUpperCase()) {
              txCharacteristic = c;
            }
          }
        }
      }

      if (rxCharacteristic != null) {
        await rxCharacteristic!.setNotifyValue(true);
        _rxSubscription = rxCharacteristic!.onValueReceived.listen(_onDataReceived);
      }

      // Monitor connection state
      _connectionSubscription = device.connectionState.listen((BluetoothConnectionState state) {
        if (state == BluetoothConnectionState.disconnected) {
          _cleanUp();
        }
      });

    } catch (e) {
      print("Error connecting: \$e");
    }
  }

  void _onDataReceived(List<int> value) {
    String chunk = utf8.decode(value, allowMalformed: true);
    _buffer.write(chunk);

    String bufferString = _buffer.toString();

    while (bufferString.contains('\n')) {
      int newlineIndex = bufferString.indexOf('\n');
      String line = bufferString.substring(0, newlineIndex + 1); // include \n

      // Remove processed line from buffer, leaving any partial next chunk
      bufferString = bufferString.substring(newlineIndex + 1);
      _buffer = StringBuffer(bufferString);

      _processLine(line.trim()); // trim removes \r and \n for processing
    }
  }

  void _processLine(String line) {
    // Expected format: \$DATA_,...*XX
    if (!line.startsWith('\$') || !line.contains('*')) {
      return; // Not a valid NMEA string
    }

    int startIdx = line.indexOf('\$');
    int starIdx = line.lastIndexOf('*');

    if (starIdx == -1 || starIdx + 3 > line.length) {
      return; // Checksum incomplete
    }

    String payload = line.substring(startIdx + 1, starIdx);
    String hexChecksum = line.substring(starIdx + 1, starIdx + 3);

    int calculatedChecksum = 0;
    for (int i = 0; i < payload.length; i++) {
      calculatedChecksum ^= payload.codeUnitAt(i);
    }

    String calculatedHex = calculatedChecksum.toRadixString(16).toUpperCase().padLeft(2, '0');

    if (calculatedHex == hexChecksum.toUpperCase()) {
      if (payload.startsWith('DATA_,')) {
        _parseDataMessage(payload.substring(6)); // strip 'DATA_,'
      }
    } else {
      print("Checksum mismatch: Expected \$calculatedHex, got \$hexChecksum");
    }
  }

  void _parseDataMessage(String csvData) {
    List<String> parts = csvData.split(',');

    if (parts.length < 54) {
      print("Incomplete data received. Parts count: \${parts.length}");
      return;
    }

    try {
      // Helper functions for safe parsing
      double pd(String s) => double.tryParse(s) ?? 0.0;
      int pi(String s) => int.tryParse(s) ?? 0;

      int idx = 0;
      double speed = pd(parts[idx++]);
      double plantedArea = pd(parts[idx++]);
      String plantedAreaUnit = parts[idx++];
      double avgRowSpacing = pd(parts[idx++]);
      double avgSeedsPerM2 = pd(parts[idx++]);
      double totalPlantedArea = pd(parts[idx++]);

      int parcel1 = pi(parts[idx++]);
      int parcel2 = pi(parts[idx++]);
      int parcel3 = pi(parts[idx++]);
      int parcel4 = pi(parts[idx++]);
      int parcel5 = pi(parts[idx++]);

      double vacuum = pd(parts[idx++]);
      double fertilizerPerArea = pd(parts[idx++]);

      List<int> unitFlows = [];
      for(int i=0; i<12; i++) unitFlows.add(pi(parts[idx++]));

      List<double> unitRowSpacings = [];
      for(int i=0; i<12; i++) unitRowSpacings.add(pd(parts[idx++]));

      List<int> unitErrors = [];
      for(int i=0; i<12; i++) unitErrors.add(pi(parts[idx++]));

      int soundState = pi(parts[idx++]);
      double totalDistance = pd(parts[idx++]);
      double distance = pd(parts[idx++]);
      double totalWorkTime = pd(parts[idx++]);
      double workTime = pd(parts[idx++]);

      double batteryVoltage = 12.0; // Missing in string per notes

      // TODO: Replace 'dataValuesNotifierProvider' with your actual provider
      // Example implementation:
      /*
      ref.read(dataValuesNotifierProvider.notifier).updateData(DataValues(
        speed: speed,
        plantedArea: plantedArea,
        plantedAreaUnit: plantedAreaUnit,
        avgRowSpacing: avgRowSpacing,
        avgSeedsPerM2: avgSeedsPerM2,
        totalPlantedArea: totalPlantedArea,
        parcel1: parcel1,
        parcel2: parcel2,
        parcel3: parcel3,
        parcel4: parcel4,
        parcel5: parcel5,
        vacuum: vacuum,
        fertilizerPerArea: fertilizerPerArea,
        unitFlows: unitFlows,
        unitRowSpacings: unitRowSpacings,
        unitErrors: unitErrors,
        soundState: soundState,
        totalDistance: totalDistance,
        distance: distance,
        totalWorkTime: totalWorkTime,
        workTime: workTime,
        batteryVoltage: batteryVoltage,
      ));
      */
    } catch(e) {
      print("Error parsing data fields: \$e");
    }
  }

  Future<void> sendConfig(String configString) async {
    if (txCharacteristic != null) {
      List<int> bytes = utf8.encode(configString);
      await txCharacteristic!.write(bytes, withoutResponse: true);
    }
  }

  void _cleanUp() {
    _rxSubscription?.cancel();
    connectedDevice = null;
    rxCharacteristic = null;
    txCharacteristic = null;
    _buffer.clear();
  }

  void disconnect() {
    connectedDevice?.disconnect();
    _cleanUp();
    _connectionSubscription?.cancel();
  }
}
