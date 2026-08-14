class MachineConfig {
  final int period; // Period
  final int holeCount; // DelikSayisi
  final int rowSpacing; // SiraUstuMesafe
  final int fertilizerPerDecare; // DonumeAtilanGubre_gr
  final int unitCount; // UniteSayisi
  final int plantingRowWidth; // EkimSiraGen
  final int soundAlert; // SesUyarisi

  // 12 Active Units
  final List<int> activeUnits; // AktifUnite1 to AktifUnite12

  final int fertilizerMotorCount; // GubreMotorSayisi

  // 4 Active Fertilizer Units
  final List<int> activeFertilizerUnits; // GubreAktifUnite1 to GubreAktifUnite4

  final String unit; // Birim
  final int wheelDiameter; // TekerCapi
  final int wheelPulseCount; // TekerPulseCount
  final int tolerance; // Tolerans

  final int greaterThan1; // Buyuktur1
  final int step1; // Adim1
  final int greaterThan2; // Buyuktur2
  final int step2; // Adim2
  final int greaterThan3; // Buyuktur3
  final int step3; // Adim3

  final int ratio; // TahvilOrani
  final int motorPulseCount; // MotorPulseCount
  final int unitFertilizerWeight; // BirimGubreAgirlik

  final int fertilizerStartPower; // GubreBaslagicGucu
  final int fertilizerCalibrationPower; // GubreKalibrasyonGucu
  final int fertilizerCalibrationTurns; // GubreKalibrasyonTurSayisi

  final int unitCalibrationPower; // UniteKalibrasyonGucu
  final int unitCalibrationTurns; // UniteKalibrasyonTurSayisi

  final int tolerance2; // Tolerans2
  final int waitTime; // Bekleme

  final int resetArea; // AlanSifirlama
  final int resetWorkTime; // CalismaZamaniSifirlama

  MachineConfig({
    required this.period,
    required this.holeCount,
    required this.rowSpacing,
    required this.fertilizerPerDecare,
    required this.unitCount,
    required this.plantingRowWidth,
    required this.soundAlert,
    required this.activeUnits,
    required this.fertilizerMotorCount,
    required this.activeFertilizerUnits,
    required this.unit,
    required this.wheelDiameter,
    required this.wheelPulseCount,
    required this.tolerance,
    required this.greaterThan1,
    required this.step1,
    required this.greaterThan2,
    required this.step2,
    required this.greaterThan3,
    required this.step3,
    required this.ratio,
    required this.motorPulseCount,
    required this.unitFertilizerWeight,
    required this.fertilizerStartPower,
    required this.fertilizerCalibrationPower,
    required this.fertilizerCalibrationTurns,
    required this.unitCalibrationPower,
    required this.unitCalibrationTurns,
    required this.tolerance2,
    required this.waitTime,
    required this.resetArea,
    required this.resetWorkTime,
  });
}
