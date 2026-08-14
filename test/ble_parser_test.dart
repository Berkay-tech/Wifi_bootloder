import 'package:flutter_test/flutter_test.dart';
import 'package:app/services/ble_parser.dart';

void main() {
  group('BleParser', () {
    test('calculateChecksum should compute correct XOR checksum', () {
      // Test case
      String payload = "\$SET,SiraUstuMesafe,150";
      String checksum = BleParser.calculateChecksum(payload);

      // Let's manually verify the XOR checksum
      // "SET,SiraUstuMesafe,150"
      // ASCII values and XOR
      int expected = 0;
      for (int i = 0; i < "SET,SiraUstuMesafe,150".length; i++) {
        expected ^= "SET,SiraUstuMesafe,150".codeUnitAt(i);
      }
      expect(checksum, expected.toRadixString(16).padLeft(2, '0').toUpperCase());
    });

    test('formatCommand should return correctly formatted NMEA string', () {
      String command = BleParser.formatCommand('SET', 'SiraUstuMesafe', '150');
      expect(command.startsWith('\$SET,SiraUstuMesafe,150*'), true);
      expect(command.endsWith('\r\n'), true);
    });
  });
}
