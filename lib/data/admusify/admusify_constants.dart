/// Konstanta API ADMUSIFY.
class AdmusifyConstants {
  static const String baseUrl = 'https://admusify.freebuff.site';

  static const Map<String, String> headers = <String, String>{
    'user-agent':
        'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Mobile Safari/537.36',
    'accept': 'application/json',
    'referer': 'https://admusify.freebuff.site/',
  };

  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration receiveTimeout = Duration(seconds: 25);

  static const List<String> sectionKeys = <String>[
    'trending',
    'pop',
    'galau',
    'dangdut',
    'akustik',
  ];

  static const Map<String, String> sectionLabels = <String, String>{
    'trending': 'Trending Indonesia',
    'pop': 'Pop Populer',
    'galau': 'Galau / Melow',
    'dangdut': 'Dangdut & Koplo',
    'akustik': 'Akustik Santai',
  };

  static const int defaultSectionLimit = 10;
  static const int searchLimit = 20;
  static const int maxRetries = 1;
}