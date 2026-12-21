import 'package:flutter/services.dart';

import '../data/models/device_info.dart';

/// MethodChannel `jaylircy/device_info` -> info perangkat (RAM, storage, model).
class DeviceInfoService {
  static const MethodChannel _method = MethodChannel('jaylircy/device_info');

  static Future<DeviceInfo> getDeviceInfo() async {
    final map =
        await _method.invokeMethod<Map<dynamic, dynamic>>('getDeviceInfo');
    return DeviceInfo.fromMap(map ?? <dynamic, dynamic>{});
  }
}
