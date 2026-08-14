import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'machine_config.dart';

class MachineConfigNotifier extends Notifier<MachineConfig> {
  @override
  MachineConfig build() {
    return MachineConfig(
      period: 1000,
      holeCount: 30,
      rowSpacing: 15, // now int
      fertilizerPerDecare: 200, // now int
      unitCount: 12,
      plantingRowWidth: 70, // now int
      soundAlert: 1,
      activeUnits: List.generate(12, (_) => 1), // All active initially
      fertilizerMotorCount: 2,
      activeFertilizerUnits: List.generate(4, (_) => 1),
      unit: "cm",
      wheelDiameter: 50, // now int
      wheelPulseCount: 360,
      tolerance: 10, // now int
      greaterThan1: 5, // now int
      step1: 1, // now int
      greaterThan2: 10, // now int
      step2: 2, // now int
      greaterThan3: 15, // now int
      step3: 3, // now int
      ratio: 2, // now int
      motorPulseCount: 360,
      unitFertilizerWeight: 5, // now int
      fertilizerStartPower: 50, // now int
      fertilizerCalibrationPower: 60, // now int
      fertilizerCalibrationTurns: 10,
      unitCalibrationPower: 70, // now int
      unitCalibrationTurns: 5,
      tolerance2: 5, // now int
      waitTime: 1000, // now int
      resetArea: 0,
      resetWorkTime: 0,
    );
  }

  void updateConfig(MachineConfig newConfig) {
    state = newConfig;
  }
}

final machineConfigProvider = NotifierProvider<MachineConfigNotifier, MachineConfig>(() {
  return MachineConfigNotifier();
});
