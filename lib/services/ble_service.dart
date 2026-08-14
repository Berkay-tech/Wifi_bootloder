import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/data_values.dart';
import '../ui/dashboard_screen.dart'; // To access the dataProvider
import 'ble_parser.dart';

// Riverpod provider for BleService instance
final bleServiceProvider = Provider<BleService>((ref) {
  return BleService(ref);
});

class BleService {
  final Ref ref;
  BluetoothCharacteristic? _txCharacteristic;
  BluetoothCharacteristic? _rxCharacteristic;
  StreamSubscription? _rxSubscription;

  final StringBuffer _rxBuffer = StringBuffer();

  BleService(this.ref);

  /// Call this when a device is connected and characteristics are discovered
  void setCharacteristics(BluetoothCharacteristic tx, BluetoothCharacteristic rx) {
    _txCharacteristic = tx;
    _rxCharacteristic = rx;

    // Subscribe to RX
    _rxCharacteristic!.setNotifyValue(true);
    _rxSubscription?.cancel();
    _rxSubscription = _rxCharacteristic!.onValueReceived.listen(_handleIncomingData);
  }

  void _handleIncomingData(List<int> value) {
    // Convert bytes to string and append to buffer
    String incoming = utf8.decode(value, allowMalformed: true);
    _rxBuffer.write(incoming);

    // Check if we have a full line (ending with \n)
    String bufferStr = _rxBuffer.toString();
    if (bufferStr.contains('\n')) {
      // We might have multiple lines, split them
      List<String> lines = bufferStr.split('\n');

      // Process all complete lines
      for (int i = 0; i < lines.length - 1; i++) {
        String line = lines[i].trim();
        if (line.isNotEmpty) {
          _processCompleteString(line);
        }
      }

      // Keep the incomplete part in the buffer
      _rxBuffer.clear();
      _rxBuffer.write(lines.last);
    }
  }

  void _processCompleteString(String payload) {
    // 1. Validate Checksum
    if (!BleParser.verifyChecksum(payload)) {
      if (kDebugMode) {
        print("BLE RX Error: Checksum mismatch on payload: \$payload");
      }
      return;
    }

    // 2. Parse and Update State
    if (payload.startsWith('\$DATA_')) {
      DataValues? parsedData = BleParser.parseDataValues(payload);
      if (parsedData != null) {
        // Find the provider and update its state
        ref.read(dataProvider.notifier).updateData(parsedData);
      }
    } else if (payload.startsWith('\$SETTING_')) {
      // Parse settings if needed
    }
  }

  /// Sends a setting update as an integer
  Future<void> sendSetting(String key, int value) async {
    if (_txCharacteristic == null) return;

    String command = BleParser.formatCommand('SET', key, value.toString());
    List<int> bytes = utf8.encode(command);

    try {
      await _txCharacteristic!.write(bytes, withoutResponse: false);
    } catch (e) {
      if (kDebugMode) {
        print("Failed to send setting: \$e");
      }
    }
  }

  /// Sends a data control update as a float
  Future<void> sendDataControl(String key, double value) async {
    if (_txCharacteristic == null) return;

    // Format float nicely without trailing zeros if possible,
    // or just toString() depending on ESP32 parser strictness.
    String strValue = value.toString();
    if (strValue.endsWith('.0')) {
      strValue = strValue.substring(0, strValue.length - 2);
    }

    String command = BleParser.formatCommand('DATA', key, strValue);
    List<int> bytes = utf8.encode(command);

    try {
      await _txCharacteristic!.write(bytes, withoutResponse: false);
    } catch (e) {
      if (kDebugMode) {
        print("Failed to send data control: \$e");
      }
    }
  }

  void dispose() {
    _rxSubscription?.cancel();
  }
}
