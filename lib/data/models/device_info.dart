/// Info perangkat dari native (DeviceInfoHandler / MethodChannel
/// `jaylircy/device_info`). Dipakai oleh PerformanceConfig (Fase 13).
class DeviceInfo {
  final String model;
  final String manufacturer;
  final String androidVersion;
  final int sdkInt;
  final int ramMb;
  final int storageTotalMb;
  final int storageFreeMb;

  const DeviceInfo({
    required this.model,
    required this.manufacturer,
    required this.androidVersion,
    required this.sdkInt,
    required this.ramMb,
    required this.storageTotalMb,
    required this.storageFreeMb,
  });

  factory DeviceInfo.fromMap(Map<dynamic, dynamic> map) {
    return DeviceInfo(
      model: (map['model'] as String?) ?? 'Unknown',
      manufacturer: (map['manufacturer'] as String?) ?? 'Unknown',
      androidVersion: (map['androidVersion'] as String?) ?? 'Unknown',
      sdkInt: (map['sdkInt'] as num?)?.toInt() ?? 0,
      ramMb: (map['ramMb'] as num?)?.toInt() ?? 0,
      storageTotalMb: (map['storageTotalMb'] as num?)?.toInt() ?? 0,
      storageFreeMb: (map['storageFreeMb'] as num?)?.toInt() ?? 0,
    );
  }

  /// Threshold rendah: RAM ≤ 3072 MB (3 GB) dianggap low-end.
  bool get isLowEnd => ramMb > 0 && ramMb <= 3072;
}
