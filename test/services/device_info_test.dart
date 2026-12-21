import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/device_info.dart';

void main() {
  group('DeviceInfo.fromMap', () {
    test('maps a complete map to all fields', () {
      final info = DeviceInfo.fromMap(<String, dynamic>{
        'model': 'Pixel 7',
        'manufacturer': 'Google',
        'androidVersion': '14',
        'sdkInt': 34,
        'ramMb': 8000,
        'storageTotalMb': 128000,
        'storageFreeMb': 64000,
      });

      expect(info.model, 'Pixel 7');
      expect(info.manufacturer, 'Google');
      expect(info.androidVersion, '14');
      expect(info.sdkInt, 34);
      expect(info.ramMb, 8000);
      expect(info.storageTotalMb, 128000);
      expect(info.storageFreeMb, 64000);
    });

    test('returns defaults for an empty map', () {
      final info = DeviceInfo.fromMap(<String, dynamic>{});

      expect(info.model, 'Unknown');
      expect(info.manufacturer, 'Unknown');
      expect(info.androidVersion, 'Unknown');
      expect(info.sdkInt, 0);
      expect(info.ramMb, 0);
      expect(info.storageTotalMb, 0);
      expect(info.storageFreeMb, 0);
    });

    test('handles num (double) values via toInt', () {
      final info = DeviceInfo.fromMap(<String, dynamic>{
        'sdkInt': 34.0,
        'ramMb': 4096.0,
        'storageTotalMb': 128000.9,
      });

      expect(info.sdkInt, 34);
      expect(info.ramMb, 4096);
      expect(info.storageTotalMb, 128000);
    });
  });

  group('DeviceInfo.isLowEnd', () {
    test('true at 2048 MB', () {
      expect(_info(ramMb: 2048).isLowEnd, isTrue);
    });

    test('true at 3072 MB (boundary, <=)', () {
      expect(_info(ramMb: 3072).isLowEnd, isTrue);
    });

    test('false at 3073 MB', () {
      expect(_info(ramMb: 3073).isLowEnd, isFalse);
    });

    test('false at 4096 MB', () {
      expect(_info(ramMb: 4096).isLowEnd, isFalse);
    });

    test('false at 0 MB (unknown, not low-end)', () {
      expect(_info(ramMb: 0).isLowEnd, isFalse);
    });
  });
}

DeviceInfo _info({required int ramMb}) => DeviceInfo(
      model: 'm',
      manufacturer: 'mf',
      androidVersion: 'v',
      sdkInt: 34,
      ramMb: ramMb,
      storageTotalMb: 1000,
      storageFreeMb: 500,
    );
