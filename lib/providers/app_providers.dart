import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/data_values.dart';
import '../services/ble_service.dart';

final dataValuesNotifierProvider = StateNotifierProvider<DataValuesNotifier, DataValues>((ref) {
  return DataValuesNotifier();
});

final bleServiceProvider = Provider<BleService>((ref) {
  return BleService(ref);
});

final connectedDeviceNameProvider = StateProvider<String?>((ref) => null);
