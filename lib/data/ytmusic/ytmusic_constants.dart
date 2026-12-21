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

  static const Map<String, String?> searchFilterParams = <String, String?>{
    'all': null,
    'songs': 'EgWKAQIIAWoMEAMQBBAJEAoQBRAV',
    'videos': 'EgWKAQIQAWoMEAMQBBAJEAoQBRAV',
    'albums': 'EgWKAQIYAWoMEAMQBBAJEAoQBRAV',
    'artists': 'EgWKAQIgAWoMEAMQBBAJEAoQBRAV',
    'playlists': 'EgWKAQIoAWoMEAMQBBAJEAoQBRAV',
  };
}
