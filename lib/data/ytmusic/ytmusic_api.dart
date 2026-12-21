import '../models/yt_browse_page.dart';
import '../models/yt_search_page.dart';
import '../models/yt_search_shelf.dart';
import '../models/yt_top_result.dart';
import '../models/yt_track.dart';
import '../models/yt_suggest_result.dart';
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

    return const YtBrowsePage(sections: []);
  }

  Future<YtBrowsePage> getHome() => browsePage('FEmusic_home');

  Future<YtBrowsePage> getExplore() => browsePage('FEmusic_explore');

  Future<YtBrowsePage> getCharts() => browsePage('FEmusic_charts');

  Future<YtBrowsePage> getMoods() => browsePage('FEmusic_moods_and_genres');

  /// Search satu halaman.
  /// - Halaman pertama: kirim query (+ params filter bila ada)
  /// - Halaman berikutnya: kirim continuation saja (query/params diabaikan)
  Future<YtSearchPage> searchPage(
    String query, {
    String filter = 'all',
    String? continuation,
  }) async {
    final normalizedFilter = filter.toLowerCase();
    final params = YtMusicConstants.searchFilterParams[normalizedFilter];

    final body = <String, dynamic>{
      'context': YtMusicConstants.webRemixContext(),
    };
    if (continuation != null) {
      body['continuation'] = continuation;
    } else {
      body['query'] = query;
      if (params != null) body['params'] = params;
    }

    final data = await client.post('search', body);

    if (continuation != null) {
      final continuationContents = _asMap(data['continuationContents']);
      if (continuationContents == null) {
        return YtSearchPage(query: query, filter: normalizedFilter);
      }

      final sectionListContinuation =
          _asMap(continuationContents['sectionListContinuation']);
      if (sectionListContinuation != null) {
        final parsed = _parseSearchContents(
          _asList(sectionListContinuation['contents']) ?? <dynamic>[],
          includeTopResult: false,
        );
        return YtSearchPage(
          query: query,
          filter: normalizedFilter,
          shelves: parsed.shelves,
          items: parsed.items,
          nextContinuation: _extractContinuation(sectionListContinuation),
          totalResults: 0,
        );
      }

      final musicShelfContinuation =
          _asMap(continuationContents['musicShelfContinuation']);
      if (musicShelfContinuation != null) {
        final items = _parseShelfItems(musicShelfContinuation['contents']);
        final nextContinuation = _extractContinuation(musicShelfContinuation);
        return YtSearchPage(
          query: query,
          filter: normalizedFilter,
          shelves: items.isEmpty
              ? const <YtSearchShelf>[]
              : <YtSearchShelf>[
                  YtSearchShelf(category: 'Results', items: items),
                ],
          items: items,
          nextContinuation: nextContinuation,
          totalResults: 0,
        );
      }

      return YtSearchPage(query: query, filter: normalizedFilter);
    }

    final tabbedSearchResultsRenderer = _asMap(
      _deep(data, const ['contents', 'tabbedSearchResultsRenderer']),
    );
    if (tabbedSearchResultsRenderer == null) {
      return YtSearchPage(query: query, filter: normalizedFilter);
    }
    final tabs = _asList(tabbedSearchResultsRenderer['tabs']);
    if (tabs == null || tabs.isEmpty) {
      return YtSearchPage(query: query, filter: normalizedFilter);
    }
    final firstTab = _asMap(tabs[0]);
    final sectionList = firstTab == null
        ? null
        : _asMap(_deep(
            firstTab, const ['tabRenderer', 'content', 'sectionListRenderer']));
    if (sectionList == null) {
      return YtSearchPage(query: query, filter: normalizedFilter);
    }

    final parsed = _parseSearchContents(
      _asList(sectionList['contents']) ?? <dynamic>[],
    );
    return YtSearchPage(
      query: query,
      filter: normalizedFilter,
      topResult: parsed.topResult,
      shelves: parsed.shelves,
      items: parsed.items,
      nextContinuation: _extractContinuation(sectionList),
      totalResults: parsed.shelves.isEmpty
          ? parsed.items.length
          : parsed.shelves
              .fold(0, (int sum, YtSearchShelf shelf) => sum + shelf.count),
    );
  }

  /// Convenience: satu halaman search dengan filter (wrapper searchPage).
  Future<YtSearchPage> searchMusic(
    String query, {
    String filter = 'all',
  }) =>
      searchPage(query, filter: filter);

  /// Autocomplete: text suggestions + entity suggestions.
  Future<YtSuggestResult> getSearchSuggestions(String input) async {
    final body = <String, dynamic>{
      'context': YtMusicConstants.webRemixContext(),
      'input': input,
    };
    final data = await client.post('music/get_search_suggestions', body);

    final suggestions = <String>[];
    final entities = <YtTrack>[];
    for (final section in _asList(data['contents']) ?? <dynamic>[]) {
      final sectionMap = _asMap(section);
      if (sectionMap == null) continue;
      final suggestionsSection =
          _asMap(sectionMap['searchSuggestionsSectionRenderer']);
      if (suggestionsSection == null) continue;
      for (final raw
          in _asList(suggestionsSection['contents']) ?? <dynamic>[]) {
        final item = _asMap(raw);
        if (item == null) continue;
        final suggestion = _asMap(item['searchSuggestionRenderer']);
        if (suggestion != null) {
          final text = YtMusicParser.getText(suggestion['suggestion']);
          if (text.isNotEmpty) suggestions.add(text);
          continue;
        }
        final entity = YtMusicParser.parseMusicItem(item);
        if (entity != null) entities.add(entity);
      }
    }

    return YtSuggestResult(
      input: input,
      suggestions: suggestions,
      entities: entities,
    );
  }

  _ParsedSearchContents _parseSearchContents(
    List<dynamic> contents, {
    bool includeTopResult = true,
  }) {
    YtTopResult? topResult;
    final shelves = <YtSearchShelf>[];
    final items = <YtTrack>[];

    for (final section in contents) {
      final sectionMap = _asMap(section);
      if (sectionMap == null) continue;

      final card = _asMap(sectionMap['musicCardShelfRenderer']);
      if (card != null) {
        if (includeTopResult) {
          final parsedCard = _parseTopResult(card);
          if (parsedCard != null) topResult = parsedCard;
        }
        for (final raw in _asList(card['contents']) ?? <dynamic>[]) {
          final item = YtMusicParser.parseMusicItem(raw);
          if (item != null) items.add(item);
        }
        continue;
      }

      final shelf = _asMap(sectionMap['musicShelfRenderer']);
      if (shelf != null) {
        final shelfItems = _parseShelfItems(shelf['contents']);
        if (shelfItems.isNotEmpty) {
          final category = YtMusicParser.getText(shelf['title']);
          shelves.add(YtSearchShelf(
            category: category.isEmpty ? 'Results' : category,
            items: shelfItems,
          ));
        }
        continue;
      }

      final itemSection = _asMap(sectionMap['itemSectionRenderer']);
      if (itemSection != null) {
        for (final raw in _asList(itemSection['contents']) ?? <dynamic>[]) {
          final item = YtMusicParser.parseMusicItem(raw);
          if (item != null) items.add(item);
        }
      }
    }

    return _ParsedSearchContents(
      topResult: topResult,
      shelves: shelves,
      items: items,
    );
  }

  YtTopResult? _parseTopResult(Map<String, dynamic> card) {
    final thumbnails = YtMusicParser.getThumbnails(card['thumbnail']);
    final titleNav = _asMap(_deep(
      card['title'],
      const ['runs', '0', 'navigationEndpoint'],
    ));
    final onTap = _asMap(card['onTap']);
    return YtTopResult(
      title: YtMusicParser.getText(card['title']),
      subtitle: YtMusicParser.getText(card['subtitle']),
      browseId: _endpointBrowseId(titleNav) ?? _endpointBrowseId(onTap),
      videoId: _endpointVideoId(titleNav) ?? _endpointVideoId(onTap),
      banner: YtMusicParser.pickBestBanner(thumbnails),
      thumbnails: thumbnails,
    );
  }

  List<YtTrack> _parseShelfItems(dynamic contents) {
    final items = <YtTrack>[];
    for (final raw in _asList(contents) ?? <dynamic>[]) {
      final item = YtMusicParser.parseMusicItem(raw);
      if (item != null) items.add(item);
    }
    return items;
  }

  String? _endpointBrowseId(dynamic endpoint) {
    final map = _asMap(endpoint);
    if (map == null) return null;
    final browse = _asMap(map['browseEndpoint']);
    return browse?['browseId'] as String?;
  }

  String? _endpointVideoId(dynamic endpoint) {
    final map = _asMap(endpoint);
    if (map == null) return null;
    final watch = _asMap(map['watchEndpoint']);
    return watch?['videoId'] as String?;
  }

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

class _ParsedSearchContents {
  const _ParsedSearchContents({
    required this.topResult,
    required this.shelves,
    required this.items,
  });

  final YtTopResult? topResult;
  final List<YtSearchShelf> shelves;
  final List<YtTrack> items;
}
