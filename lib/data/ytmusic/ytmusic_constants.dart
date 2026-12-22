/// Konstanta request YouTube Music (Web Remix & Innertube client).
///
/// Innertube client version diupdate agar tidak kena HTTP 400
/// "Precondition check failed" saat YouTube ganti versi client.
abstract class YtMusicConstants {
  static const String webRemixClientName = 'WEB_REMIX';
  static const String webRemixClientVersion = '1.20260401.01.00';

  /// Innertube ANDROID (ganti ANDROID_MUSIC sebagai primary Innertube).
  static const String androidClientName = 'ANDROID';
  static const String androidClientVersion = '21.03.36';
  static const int androidSdkVersion = 36;

  /// Innertube ANDROID_VR.
  static const String androidVrClientName = 'ANDROID_VR';
  static const String androidVrClientVersion = '1.65.10';
  static const int androidVrSdkVersion = 32;

  /// Innertube IOS.
  static const String iosClientName = 'IOS';
  static const String iosClientVersion = '20.11.6';

  static const String hl = 'id';
  static const String gl = 'ID';

  static Map<String, dynamic> webRemixContext() => <String, dynamic>{
        'client': <String, dynamic>{
          'clientName': webRemixClientName,
          'clientVersion': webRemixClientVersion,
          'hl': hl,
          'gl': gl,
        },
      };

  /// Context Innertube ANDROID. [visitorData] disisipkan ke client kalau ada.
  static Map<String, dynamic> androidContext({String? visitorData}) =>
      <String, dynamic>{
        'client': <String, dynamic>{
          'clientName': androidClientName,
          'clientVersion': androidClientVersion,
          'androidSdkVersion': androidSdkVersion,
          'hl': hl,
          'gl': gl,
          if (visitorData != null) 'visitorData': visitorData,
        },
      };

  static Map<String, dynamic> androidVrContext({String? visitorData}) =>
      <String, dynamic>{
        'client': <String, dynamic>{
          'clientName': androidVrClientName,
          'clientVersion': androidVrClientVersion,
          'androidSdkVersion': androidVrSdkVersion,
          'deviceMake': 'Oculus',
          'deviceModel': 'Quest 3',
          'osName': 'Android',
          'osVersion': '12L',
          'hl': hl,
          'gl': gl,
          if (visitorData != null) 'visitorData': visitorData,
        },
      };

  static Map<String, dynamic> iosContext({String? visitorData}) =>
      <String, dynamic>{
        'client': <String, dynamic>{
          'clientName': iosClientName,
          'clientVersion': iosClientVersion,
          'deviceMake': 'Apple',
          'deviceModel': 'iPhone10,4',
          'osName': 'iPhone',
          'osVersion': '16.7.7.20H330',
          'hl': hl,
          'gl': gl,
          if (visitorData != null) 'visitorData': visitorData,
        },
      };

  static const String defaultUserAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';

  static const String androidUserAgent =
      'com.google.android.youtube/21.03.36(Linux; U; Android 16; en_US; '
      'SM-S908E Build/TP1A.220624.014) gzip';

  static const String androidVrUserAgent =
      'com.google.android.apps.youtube.vr.oculus/1.65.10 (Linux; U; Android 12L; '
      'eureka-user Build/SQ3A.220605.009.A1) gzip';

  static const String iosUserAgent =
      'com.google.ios.youtube/20.11.6 (iPhone10,4; U; CPU iOS 16_7_7 like '
      'Mac OS X;)';

  /// Header player per Innertube client (X-YouTube-Client-Name/Version).
  static const Map<String, String> androidPlayerHeaders = <String, String>{
    'X-YouTube-Client-Name': '3',
    'X-YouTube-Client-Version': androidClientVersion,
  };

  static const Map<String, String> androidVrPlayerHeaders = <String, String>{
    'X-YouTube-Client-Name': '28',
    'X-YouTube-Client-Version': androidVrClientVersion,
  };

  static const Map<String, String> iosPlayerHeaders = <String, String>{
    'X-YouTube-Client-Name': '5',
    'X-YouTube-Client-Version': iosClientVersion,
  };

  static const Map<String, String?> searchFilterParams = <String, String?>{
    'all': null,
    'songs': 'EgWKAQIIAWoMEAMQBBAJEAoQBRAV',
    'videos': 'EgWKAQIQAWoMEAMQBBAJEAoQBRAV',
    'albums': 'EgWKAQIYAWoMEAMQBBAJEAoQBRAV',
    'artists': 'EgWKAQIgAWoMEAMQBBAJEAoQBRAV',
    'playlists': 'EgWKAQIoAWoMEAMQBBAJEAoQBRAV',
  };
}
