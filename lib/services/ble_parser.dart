import '../models/data_values.dart';
import '../models/machine_config.dart';

class BleParser {
  /// Calculates the XOR checksum of a given NMEA-style string between '$' and '*'.
  /// Returns a two-character uppercase hex string.
  static String calculateChecksum(String payload) {
    int checksum = 0;

    // Find boundaries
    int start = payload.indexOf('\$');
    int end = payload.indexOf('*');

    // Fallbacks if characters are not found
    if (start == -1) {
      start = 0;
    } else {
      start += 1; // Start after '$'
    }

    if (end == -1) {
      end = payload.length;
    }

    String dataToHash = payload.substring(start, end);

    for (int i = 0; i < dataToHash.length; i++) {
      checksum ^= dataToHash.codeUnitAt(i);
    }

    return checksum.toRadixString(16).padLeft(2, '0').toUpperCase();
  }

  /// Verifies if a given string has a valid checksum.
  static bool verifyChecksum(String payload) {
    int end = payload.indexOf('*');
    if (end == -1 || end + 2 >= payload.length) return false;

    String providedChecksum = payload.substring(end + 1, end + 3);
    String calculatedChecksum = calculateChecksum(payload);

    return providedChecksum == calculatedChecksum;
  }

  /// Safely parses a double from a string
  static double _parseDouble(String val, [double def = 0.0]) {
    return double.tryParse(val) ?? def;
  }

  /// Safely parses an integer from a string
  static int _parseInt(String val, [int def = 0]) {
    return int.tryParse(val) ?? def;
  }

  /// Parses the $DATA_ string into a DataValues object.
  static DataValues? parseDataValues(String payload) {
    // Basic verification and cleanup
    if (!payload.startsWith('\$DATA_')) return null;

    // Clean trailing \r\n and checksum if present
    String cleanPayload = payload.trim();
    int asteriskIdx = cleanPayload.indexOf('*');
    if (asteriskIdx != -1) {
      cleanPayload = cleanPayload.substring(0, asteriskIdx);
    }

    List<String> parts = cleanPayload.split(',');

    if (parts.length < 54) return null;

    try {
      return DataValues(
        speed: _parseDouble(parts[1]),
        plantedArea: _parseDouble(parts[2]),
        plantedAreaUnit: parts[3],
        avgRowSpacing: _parseDouble(parts[4]),
        avgSeedsPerM2: _parseDouble(parts[5]),
        totalPlantedArea: _parseDouble(parts[6]),
        parcel1: _parseDouble(parts[7]),
        parcel2: _parseDouble(parts[8]),
        parcel3: _parseDouble(parts[9]),
        parcel4: _parseDouble(parts[10]),
        parcel5: _parseDouble(parts[11]),
        vacuum: _parseDouble(parts[12]),
        fertilizerPerArea: _parseDouble(parts[13]),
        unitFlows: List.generate(12, (i) => _parseDouble(parts[14 + i])),
        unitRowSpacings: List.generate(12, (i) => _parseDouble(parts[26 + i])),
        unitErrors: List.generate(12, (i) => _parseInt(parts[38 + i])),
        soundState: _parseInt(parts[50]),
        totalDistance: _parseDouble(parts[51]),
        distance: _parseDouble(parts[52]),
        totalWorkTime: _parseDouble(parts[53]),
        workTime: _parseDouble(parts[54]),
      );
    } catch (e) {
      return null; // Parsing failed
    }
  }

  /// Parses the $SETTING_ string into a MachineConfig object.
  static MachineConfig? parseMachineConfig(String payload) {
    if (!payload.startsWith('\$SETTING_')) return null;

    String cleanPayload = payload.trim();
    int asteriskIdx = cleanPayload.indexOf('*');
    if (asteriskIdx != -1) {
      cleanPayload = cleanPayload.substring(0, asteriskIdx);
    }

    List<String> parts = cleanPayload.split(',');

    if (parts.length < 46) return null;

    try {
      return MachineConfig(
        period: _parseInt(parts[1]),
        holeCount: _parseInt(parts[2]),
        rowSpacing: _parseDouble(parts[3]),
        fertilizerPerDecare: _parseDouble(parts[4]),
        unitCount: _parseInt(parts[5]),
        plantingRowWidth: _parseDouble(parts[6]),
        soundAlert: _parseInt(parts[7]),
        activeUnits: List.generate(12, (i) => _parseInt(parts[8 + i])), // 8 to 19
        fertilizerMotorCount: _parseInt(parts[20]),
        activeFertilizerUnits: List.generate(4, (i) => _parseInt(parts[21 + i])), // 21 to 24
        unit: parts[25],
        wheelDiameter: _parseDouble(parts[26]),
        wheelPulseCount: _parseInt(parts[27]),
        tolerance: _parseDouble(parts[28]),
        greaterThan1: _parseDouble(parts[29]),
        step1: _parseDouble(parts[30]),
        greaterThan2: _parseDouble(parts[31]),
        step2: _parseDouble(parts[32]),
        greaterThan3: _parseDouble(parts[33]),
        step3: _parseDouble(parts[34]),
        ratio: _parseDouble(parts[35]),
        motorPulseCount: _parseInt(parts[36]),
        unitFertilizerWeight: _parseDouble(parts[37]),
        fertilizerStartPower: _parseDouble(parts[38]),
        fertilizerCalibrationPower: _parseDouble(parts[39]),
        fertilizerCalibrationTurns: _parseInt(parts[40]),
        unitCalibrationPower: _parseDouble(parts[41]),
        unitCalibrationTurns: _parseInt(parts[42]),
        tolerance2: _parseDouble(parts[43]),
        waitTime: _parseDouble(parts[44]),
        resetArea: _parseInt(parts[45]),
        resetWorkTime: _parseInt(parts[46]),
      );
    } catch (e) {
      return null; // Parsing failed
    }
  }

  /// Creates an outbound command string.
  /// Example formatCommand('SET', 'SiraUstuMesafe', '150');
  static String formatCommand(String type, String key, String value) {
    String baseString = "\$$type,$key,$value";
    String checksum = calculateChecksum(baseString);
    return "$baseString*$checksum\r\n";
  }
}
