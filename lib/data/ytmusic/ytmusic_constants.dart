/// Konstanta request YouTube Music (Web Remix & Android Music).
abstract class YtMusicConstants {
  static const String webRemixClientName = 'WEB_REMIX';
  static const String webRemixClientVersion = '1.20260401.01.00';
  static const String androidMusicClientName = 'ANDROID_MUSIC';
  static const String androidMusicClientVersion = '9.50.51';
  static const int androidSdkVersion = 33;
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

  static Map<String, dynamic> androidMusicContext() => <String, dynamic>{
        'client': <String, dynamic>{
          'clientName': androidMusicClientName,
          'clientVersion': androidMusicClientVersion,
          'androidSdkVersion': androidSdkVersion,
          'hl': hl,
          'gl': gl,
        },
      };

  static const String defaultUserAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';

  static const String androidMusicUserAgent =
      'com.google.android.apps.youtube.music/9.50.51 (Linux; U; Android 13) gzip';

  static const String androidVrClientName = 'ANDROID_VR';
  static const String androidVrClientVersion = '1.60.19';
  static const String iosClientName = 'IOS';
  static const String iosClientVersion = '19.45.4';
  static const String androidVrUserAgent =
      'com.google.android.apps.youtube.vr.oculus/1.60.19 '
      '(Linux; U; Android 12; GB) gzip';
  static const String iosUserAgent =
      'com.google.ios.youtube/19.45.4 (iPhone16,2; U; CPU iOS 18_1_0 '
      'like Mac OS X;)';

  static Map<String, dynamic> androidVrContext() => <String, dynamic>{
        'client': <String, dynamic>{
          'clientName': androidVrClientName,
          'clientVersion': androidVrClientVersion,
          'androidSdkVersion': 32,
          'deviceMake': 'Oculus',
          'deviceModel': 'Quest 3',
          'osName': 'Android',
          'osVersion': 12,
          'hl': hl,
          'gl': gl,
        },
      };

  static Map<String, dynamic> iosContext() => <String, dynamic>{
        'client': <String, dynamic>{
          'clientName': iosClientName,
          'clientVersion': iosClientVersion,
          'deviceMake': 'Apple',
          'deviceModel': 'iPhone16,2',
          'osName': 'iPhone',
          'osVersion': '18.1.0.22B83',
          'hl': hl,
          'gl': gl,
        },
      };

  /// Header player per client (X-YouTube-Client-Name/Version + Origin/Referer).
  static const Map<String, String> androidMusicPlayerHeaders = <String, String>{
    'X-YouTube-Client-Name': '21',
    'X-YouTube-Client-Version': androidMusicClientVersion,
    'Origin': 'https://music.youtube.com',
    'Referer': 'https://music.youtube.com/',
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
