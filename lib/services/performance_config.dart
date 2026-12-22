import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/device_info.dart';
import 'device_info_service.dart';

/// Konfigurasi performa perangkat (dipakai Fase 13 untuk menyesuaikan
/// visualizer/quality pada perangkat low-end).
class PerformanceConfig {
  final bool isLowEnd;
  final DeviceInfo? deviceInfo;

  const PerformanceConfig({this.isLowEnd = false, this.deviceInfo});

  static PerformanceConfig fromDevice(DeviceInfo info) => PerformanceConfig(
        isLowEnd: info.isLowEnd,
        deviceInfo: info,
      );
}

/// Provider yang di-load saat app start / Profile dibuka.
/// Default: isLowEnd = false sampai device info selesai di-fetch.
final performanceConfigProvider =
    FutureProvider<PerformanceConfig>((ref) async {
  try {
    final info = await DeviceInfoService.getDeviceInfo();
    return PerformanceConfig.fromDevice(info);
  } catch (_) {
    return const PerformanceConfig(isLowEnd: false);
  }
});

/// Info perangkat lengkap (digunakan layar Profile).
final deviceInfoProvider = FutureProvider<DeviceInfo>((ref) async {
  return DeviceInfoService.getDeviceInfo();
});
