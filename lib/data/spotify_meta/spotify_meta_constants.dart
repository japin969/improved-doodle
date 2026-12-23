/// Konstanta dan helper util untuk modul metadata Spotify.
class SpotifyMetaConstants {
  static const String defaultUserAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';

  static const String deezerBaseUrl = 'https://api.deezer.com';
  static const String itunesBaseUrl = 'https://itunes.apple.com';
  static const String spotifyBaseUrl = 'https://open.spotify.com';

  static const int defaultSearchLimit = 10;
  static const int maxSearchLimit = 30;

  static String formatDuration(int seconds) {
    final safe = seconds < 0 ? 0 : seconds;
    final minutes = safe ~/ 60;
    final remaining = safe % 60;
    return '$minutes:${remaining.toString().padLeft(2, '0')}';
  }

  static String formatDurationMs(int ms) => formatDuration(ms ~/ 1000);

  static const Map<String, String> webHeaders = <String, String>{
    'user-agent': defaultUserAgent,
    'accept-language': 'id-ID,id;q=0.9',
    'accept': 'application/json',
  };
}
