/// Konstanta API SoundCloud.
class SoundcloudConstants {
  static const String webBaseUrl = 'https://soundcloud.com';
  static const String apiBaseUrl = 'https://api-v2.soundcloud.com';

  static const Map<String, String> headers = <String, String>{
    'user-agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
    'accept-language': 'id-ID,id;q=0.9',
  };

  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Cache client_id ~30 menit
  static const Duration clientIdCacheTtl = Duration(minutes: 30);

  // Regex untuk scrape client_id dari JS assets
  static const String clientIdRegex = r'client_id:"([A-Za-z0-9]+)"';

  // Asset JS URL pattern
  static const String assetJsPattern = r'https://a-v2\.sndcdn\.com/assets/[^"]+\.js';
}