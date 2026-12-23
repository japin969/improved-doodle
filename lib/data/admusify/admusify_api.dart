import 'admusify_client.dart';
import 'admusify_constants.dart';
import 'admusify_search_result.dart';
import 'admusify_section.dart';
import 'admusify_stream_result.dart';
import 'admusify_lyrics_result.dart';

/// API high-level untuk ADMUSIFY: search, section, stream, lyrics.
class AdmusifyApi {
  AdmusifyApi({AdmusifyClient? client}) : _client = client ?? AdmusifyClient();

  final AdmusifyClient _client;

  /// Search lagu/album/artis: GET /api/search?q=<keyword>
  Future<AdmusifySearchResult> search(String query) async {
    final data = await _client.get('/api/search', queryParameters: {'q': query});
    return AdmusifySearchResult.fromJson(data as Map<String, dynamic>);
  }

  /// Ambil satu section: GET /api/section?key=<key>&limit=10
  Future<AdmusifySection> getSection(String key, {int limit = AdmusifyConstants.defaultSectionLimit}) async {
    final data = await _client.get('/api/section', queryParameters: {'key': key, 'limit': limit});
    return AdmusifySection.fromJson(data as Map<String, dynamic>);
  }

  /// Ambil multiple sections untuk Home feed.
  Future<List<AdmusifySection>> getHomeSections({
    List<String> keys = AdmusifyConstants.sectionKeys,
    int limit = AdmusifyConstants.defaultSectionLimit,
  }) async {
    final futures = keys.map((key) => getSection(key, limit: limit)).toList();
    final results = await Future.wait<AdmusifySection>(futures);
    return results;
  }

  /// Stream full track: GET /api/stream?id=<id>&title=<title>&artist=<artist>&duration=<sec>&preview=<preview>
  /// Hanya boleh diputar jika full == true && urls tidak kosong.
  Future<AdmusifyStreamResult> stream({
    required String id,
    String? title,
    String? artist,
    int? duration,
    String? preview,
  }) async {
    final query = <String, dynamic>{
      'id': id,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (duration != null) 'duration': duration,
      if (preview != null) 'preview': preview,
    };
    final data = await _client.get('/api/stream', queryParameters: query);
    return AdmusifyStreamResult.fromJson(data as Map<String, dynamic>);
  }

  /// Lirik: GET /api/lyrics?title=<title>&artist=<artist>&album=<album>&duration=<sec>
  Future<AdmusifyLyricsResult> lyrics({
    required String title,
    String? artist,
    String? album,
    int? duration,
  }) async {
    final query = <String, dynamic>{
      'title': title,
      if (artist != null) 'artist': artist,
      if (album != null) 'album': album,
      if (duration != null) 'duration': duration,
    };
    final data = await _client.get('/api/lyrics', queryParameters: query);
    return AdmusifyLyricsResult.fromJson(data as Map<String, dynamic>);
  }

  void dispose() => _client.dispose();
}