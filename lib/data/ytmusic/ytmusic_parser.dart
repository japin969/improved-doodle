import '../models/yt_section.dart';
import '../models/yt_thumbnail.dart';
import '../models/yt_track.dart';

/// Pure parser untuk respons JSON YouTube Music.
///
/// Metode semua statis dan tanpa network, sehingga aman diuji offline.
abstract class YtMusicParser {
  YtMusicParser._();

  static String getText(dynamic obj) {
    if (obj == null) return '';
    if (obj is String) return obj;
    final map = _asMap(obj);
    if (map == null) return '';
    final simpleText = map['simpleText'];
    if (simpleText is String) return simpleText;
    final runs = map['runs'];
    if (runs is List) {
      final buffer = StringBuffer();
      for (final run in runs) {
        final runMap = _asMap(run);
        final text = runMap?['text'];
        if (text is String) buffer.write(text);
      }
      return buffer.toString();
    }
    return '';
  }

  static List<YtThumbnail> getThumbnails(dynamic obj) {
    const paths = <List<String>>[
      <String>['musicThumbnailRenderer', 'thumbnail', 'thumbnails'],
      <String>[
        'thumbnail',
        'musicThumbnailRenderer',
        'thumbnail',
        'thumbnails'
      ],
      <String>['croppedSquareThumbnailRenderer', 'thumbnail', 'thumbnails'],
      <String>['thumbnail', 'thumbnails'],
      <String>['thumbnails'],
    ];
    for (final path in paths) {
      final list = _deepList(obj, path);
      if (list != null && list.isNotEmpty) {
        return list.map(_toThumbnail).whereType<YtThumbnail>().toList();
      }
    }
    return const <YtThumbnail>[];
  }

  static String? pickBestBanner(List<YtThumbnail> thumbs) {
    if (thumbs.isEmpty) return null;
    final last = thumbs.last;
    return last.url.isEmpty ? thumbs.first.url : last.url;
  }

  static YtTrack? parseMusicItem(dynamic item) {
    if (item == null) return null;
    final map = _asMap(item);
    if (map == null) return null;

    final navigationButton = _asMap(map['musicNavigationButtonRenderer']);
    if (navigationButton != null) {
      final clickCommand = _asMap(navigationButton['clickCommand']);
      final browseEndpoint = _asMap(clickCommand?['browseEndpoint']);
      return YtTrack(
        title: getText(navigationButton['buttonText']),
        browseId: browseEndpoint?['browseId'] as String?,
        extra: browseEndpoint?['params'] as String?,
        color: _asString(
            _deep(navigationButton, const ['solid', 'leftStripeColor'])),
        thumbnails: const <YtThumbnail>[],
      );
    }

    final responsive = _asMap(map['musicResponsiveListItemRenderer']);
    final twoRow = _asMap(map['musicTwoRowItemRenderer']);
    final renderer = responsive ?? twoRow;
    if (renderer == null) return null;

    if (responsive != null) {
      return _parseResponsive(responsive);
    }
    if (twoRow == null) return null;
    return _parseTwoRow(twoRow);
  }

  static List<YtSection> parseShelvesFromContents(List<dynamic> contents) {
    final sections = <YtSection>[];
    for (final content in contents) {
      final sectionMap = _asMap(content);
      if (sectionMap == null) continue;

      final shelf = _asMap(sectionMap['musicCarouselShelfRenderer']) ??
          _asMap(sectionMap['musicImmersiveCarouselShelfRenderer']) ??
          _asMap(sectionMap['musicShelfRenderer']) ??
          _asMap(sectionMap['gridRenderer']);
      if (shelf == null) continue;

      final header = _asMap(shelf['header']);
      final carouselHeader =
          _asMap(header?['musicCarouselShelfBasicHeaderRenderer']);
      final gridHeader = _asMap(header?['gridHeaderRenderer']);

      String title;
      String? seeAllBrowseId;
      if (carouselHeader != null) {
        title = getText(carouselHeader['title']);
        final moreButton = _asMap(
            _asMap(carouselHeader['moreContentButton'])?['buttonRenderer']);
        final navigation = _asMap(moreButton?['navigationEndpoint']);
        final browse = _asMap(navigation?['browseEndpoint']);
        seeAllBrowseId = browse?['browseId'] as String?;
      } else if (gridHeader != null) {
        title = getText(gridHeader['title']);
        seeAllBrowseId = null;
      } else {
        title = getText(shelf['title']);
        if (title.isEmpty) title = 'Items';
        final bottom = _asMap(shelf['bottomEndpoint']);
        final browse = _asMap(bottom?['browseEndpoint']);
        seeAllBrowseId = browse?['browseId'] as String?;
      }

      final rawItems =
          _asList(shelf['contents']) ?? _asList(shelf['items']) ?? <dynamic>[];
      final items = <YtTrack>[];
      for (final raw in rawItems) {
        final parsed = parseMusicItem(raw);
        if (parsed != null) items.add(parsed);
      }
      if (items.isEmpty) continue;

      final bannerThumbnails = getThumbnails(shelf['backgroundImage']);
      sections.add(YtSection(
        title: title,
        seeAllBrowseId: seeAllBrowseId,
        banner: pickBestBanner(bannerThumbnails),
        bannerThumbnails: bannerThumbnails,
        items: items,
      ));
    }
    return sections;
  }

  static YtTrack? _parseResponsive(Map<String, dynamic> r) {
    final columns = _asList(r['flexColumns']) ?? <dynamic>[];
    Map<String, dynamic>? columnAt(int index) {
      if (index < 0 || index >= columns.length) return null;
      return _asMap(columns[index]);
    }

    final titleColumn = _asMap(
      columnAt(0)?['musicResponsiveListItemFlexColumnRenderer'],
    );
    final subtitleColumn = _asMap(
      columnAt(1)?['musicResponsiveListItemFlexColumnRenderer'],
    );
    final extraColumn = _asMap(
      columnAt(2)?['musicResponsiveListItemFlexColumnRenderer'],
    );

    final title = getText(titleColumn?['text']);
    final subtitle = getText(subtitleColumn?['text']);
    final extra = getText(extraColumn?['text']);

    final nav = _asMap(r['navigationEndpoint']) ?? const <String, dynamic>{};
    final overlayWatch = _asMap(_deep(r, const [
      'overlay',
      'musicItemThumbnailOverlayRenderer',
      'content',
      'musicPlayButtonRenderer',
      'playNavigationEndpoint',
      'watchEndpoint',
    ]));
    final flexNav = _asMap(
        _deep(titleColumn, const ['text', 'runs', '0', 'navigationEndpoint']));

    final String? videoId = (overlayWatch?['videoId'] as String?) ??
        (_asMap(flexNav?['watchEndpoint'])?['videoId'] as String?) ??
        (_asMap(nav['watchEndpoint'])?['videoId'] as String?) ??
        (_asMap(r['playlistItemData'])?['videoId'] as String?);

    final String? browseId =
        (_asMap(nav['browseEndpoint'])?['browseId'] as String?) ??
            (_asMap(flexNav?['browseEndpoint'])?['browseId'] as String?);

    final String? playlistId =
        _asMap(nav['watchEndpoint'])?['playlistId'] as String?;

    final artists = <YtArtistRef>[];
    YtAlbumRef? album;
    final subtitleText = _asMap(subtitleColumn?['text']);
    final runs = _asList(subtitleText?['runs']) ?? <dynamic>[];
    for (final run in runs) {
      final runMap = _asMap(run);
      if (runMap == null) continue;
      final runNav = _asMap(runMap['navigationEndpoint']);
      final browse = _asMap(runNav?['browseEndpoint']);
      final browseId = browse?['browseId'] as String?;
      final pageType = _asString(_deep(
        browse,
        const [
          'browseEndpointContextSupportedConfigs',
          'browseEndpointContextMusicConfig',
          'pageType',
        ],
      ));
      final name = runMap['text'] is String ? runMap['text'] as String : '';
      final isArtist = pageType == 'MUSIC_PAGE_TYPE_ARTIST' ||
          (browseId != null && browseId.startsWith('UC'));
      final isAlbum = pageType == 'MUSIC_PAGE_TYPE_ALBUM' ||
          (browseId != null && browseId.startsWith('MPREb_'));
      if (isArtist) {
        artists.add(YtArtistRef(name: name, browseId: browseId));
      }
      if (isAlbum) {
        album = YtAlbumRef(name: name, browseId: browseId);
      }
    }

    final thumbnails = getThumbnails(r['thumbnail']);
    return YtTrack(
      videoId: videoId,
      browseId: browseId,
      playlistId: playlistId,
      title: title,
      subtitle: subtitle,
      extra: extra,
      durationText: _durationText(extra, subtitle),
      artists: artists,
      album: album,
      thumbnails: thumbnails,
      banner: pickBestBanner(thumbnails),
    );
  }

  static YtTrack? _parseTwoRow(Map<String, dynamic> r) {
    final nav = _asMap(r['navigationEndpoint']) ?? const <String, dynamic>{};
    final watch = _asMap(nav['watchEndpoint']);
    final browse = _asMap(nav['browseEndpoint']);

    final videoId = watch?['videoId'] as String?;
    final browseId = browse?['browseId'] as String?;
    final playlistId = (watch?['playlistId'] ?? browse?['browseId']) as String?;

    final thumbnails = getThumbnails(r['thumbnailRenderer']);
    final title = getText(r['title']);
    final subtitle = getText(r['subtitle']);

    return YtTrack(
      videoId: videoId,
      browseId: browseId,
      playlistId: playlistId,
      title: title,
      subtitle: subtitle,
      thumbnails: thumbnails,
      banner: pickBestBanner(thumbnails),
      durationText: _durationText(null, subtitle),
    );
  }

  static String? _durationText(String? extra, String? subtitle) {
    final pattern = RegExp(r'\b\d{1,2}:\d{2}(:\d{2})?\b');
    final fromExtra = _durationMatch(extra, pattern);
    if (fromExtra != null) return fromExtra;
    return _durationMatch(subtitle, pattern);
  }

  static String? _durationMatch(String? value, RegExp pattern) {
    if (value == null) return null;
    final match = pattern.firstMatch(value);
    return match?.group(0);
  }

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

  static List<dynamic>? _deepList(dynamic root, List<String> path) {
    final value = _deep(root, path);
    return value is List ? value : null;
  }

  static List<dynamic>? _asList(dynamic value) => value is List ? value : null;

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

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return null;
  }

  static String? _asString(dynamic value) => value is String ? value : null;

  static YtThumbnail? _toThumbnail(dynamic item) {
    final map = _asMap(item);
    if (map == null) return null;
    final url = map['url'];
    if (url is! String) return null;
    return YtThumbnail(
      url: url,
      width: _asInt(map['width']),
      height: _asInt(map['height']),
    );
  }
}
