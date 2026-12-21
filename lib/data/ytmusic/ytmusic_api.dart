import '../models/yt_browse_page.dart';
import 'ytmusic_constants.dart';
import 'ytmusic_client.dart';
import 'ytmusic_parser.dart';

/// Browse API untuk home/explore/charts/moods + continuation.
class YtMusicApi {
  YtMusicApi({YtMusicClient? client}) : client = client ?? YtMusicClient();

  final YtMusicClient client;

  /// Browse satu halaman.
  /// - Halaman pertama: kirim browseId (params opsional)
  /// - Halaman berikutnya: kirim continuation (browseId diabaikan server)
  Future<YtBrowsePage> browsePage(
    String browseId, {
    String? continuation,
    String? params,
  }) async {
    final body = <String, dynamic>{
      'context': YtMusicConstants.webRemixContext(),
    };
    if (continuation != null) {
      body['continuation'] = continuation;
    } else {
      body['browseId'] = browseId;
      if (params != null) body['params'] = params;
    }

    final data = await client.post('browse', body);

    final sectionList = _asMap(_deep(data, const [
      'contents',
      'singleColumnBrowseResultsRenderer',
      'tabs',
      '0',
      'tabRenderer',
      'content',
      'sectionListRenderer',
    ]));
    if (sectionList != null) {
      final sections = YtMusicParser.parseShelvesFromContents(
        _asList(sectionList['contents']) ?? <dynamic>[],
      );
      final nextContinuation = _extractContinuation(sectionList);
      final bannerThumbnails = YtMusicParser.getThumbnails(data['background']);
      return YtBrowsePage(
        sections: sections,
        nextContinuation: nextContinuation,
        banner: YtMusicParser.pickBestBanner(bannerThumbnails),
        bannerThumbnails: bannerThumbnails,
      );
    }

    final continuationList = _asMap(_deep(data, const [
      'continuationContents',
      'sectionListContinuation',
    ]));
    if (continuationList != null) {
      final sections = YtMusicParser.parseShelvesFromContents(
        _asList(continuationList['contents']) ?? <dynamic>[],
      );
      final nextContinuation = _extractContinuation(continuationList);
      return YtBrowsePage(
        sections: sections,
        nextContinuation: nextContinuation,
      );
    }

    return const YtBrowsePage(sections: <YtSection>[]);
  }

  Future<YtBrowsePage> getHome() => browsePage('FEmusic_home');

  Future<YtBrowsePage> getExplore() => browsePage('FEmusic_explore');

  Future<YtBrowsePage> getCharts() => browsePage('FEmusic_charts');

  Future<YtBrowsePage> getMoods() => browsePage('FEmusic_moods_and_genres');

  String? _extractContinuation(Map<String, dynamic> node) {
    final continuations = node['continuations'];
    if (continuations is! List || continuations.isEmpty) return null;
    final first = continuations.first;
    if (first is! Map) return null;
    for (final key in const <String>[
      'nextContinuationData',
      'nextRadioContinuationData',
    ]) {
      final continuationData = first[key];
      if (continuationData is Map) {
        final continuation = continuationData['continuation'];
        if (continuation is String && continuation.isNotEmpty) {
          return continuation;
        }
      }
    }
    return null;
  }

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      final result = <String, dynamic>{};
      value.forEach((key, mapValue) {
        result[key.toString()] = mapValue;
      });
      return result;
    }
    return null;
  }

  static List<dynamic>? _asList(dynamic value) => value is List ? value : null;

  static dynamic _deep(dynamic root, List<String> path) {
    dynamic current = root;
    for (final key in path) {
      if (current is Map) {
        current = current[key];
      } else if (current is List) {
        final index = int.tryParse(key);
        current = index == null || index < 0 || index >= current.length
            ? null
            : current[index];
      } else {
        return null;
      }
    }
    return current;
  }
}
