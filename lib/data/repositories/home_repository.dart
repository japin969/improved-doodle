import 'dart:async';

import 'package:jaylircy/data/admusify/admusify_api.dart';
import 'package:jaylircy/data/admusify/admusify_constants.dart';
import 'package:jaylircy/data/admusify/admusify_section.dart';
import 'package:jaylircy/data/models/yt_section.dart';
import 'package:jaylircy/data/models/yt_track.dart';
import 'package:jaylircy/data/models/yt_browse_page.dart';
import 'package:jaylircy/data/models/yt_search_page.dart';
import 'package:jaylircy/data/soundcloud/soundcloud_api.dart';
import 'package:jaylircy/data/soundcloud/soundcloud_track.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';

/// Halaman feed Home multi-source.
class HomeFeedPage {
  final List<YtSection> sections;
  final String? ytNextContinuation;
  final bool fromCache;

  const HomeFeedPage({
    required this.sections,
    this.ytNextContinuation,
    this.fromCache = false,
  });

  bool get hasMore => ytNextContinuation != null && ytNextContinuation!.isNotEmpty;
}

/// Repository untuk Home feed: merge YTMusic + ADMUSIFY + SoundCloud + curated searches.
class HomeRepository {
  HomeRepository({
    YtMusicApi? ytMusicApi,
    AdmusifyApi? admusifyApi,
    SoundcloudApi? soundcloudApi,
  })  : _ytMusicApi = ytMusicApi ?? YtMusicApi(),
        _admusifyApi = admusifyApi ?? AdmusifyApi(),
        _soundcloudApi = soundcloudApi ?? SoundcloudApi();

  final YtMusicApi _ytMusicApi;
  final AdmusifyApi _admusifyApi;
  final SoundcloudApi _soundcloudApi;

  // Cache in-memory TTL 10 menit
  HomeFeedPage? _cachedFeed;
  DateTime? _cacheTimestamp;
  static const Duration _cacheTtl = Duration(minutes: 10);

  bool _isCacheValid() {
    if (_cachedFeed == null || _cacheTimestamp == null) return false;
    return DateTime.now().difference(_cacheTimestamp!) < _cacheTtl;
  }

  /// Ambil Home feed: parallel fetch multi-source, merge, dedupe, playable-first.
  /// forceRefresh: bypass cache (pull-to-refresh).
  Future<HomeFeedPage> getHomeFeed({bool forceRefresh = false}) async {
    if (!forceRefresh && _isCacheValid()) {
      return _cachedFeed!;
    }

    // Parallel fetch semua sumber dengan timeout & graceful error handling
    final results = await Future.wait<dynamic>(<Future<dynamic>>[
      _safeYtMusicHome(),
      _safeYtMusicCharts(),
      _safeCuratedSearches(),
      _safeAdmusifySections(),
      _safeSoundcloudCharts(),
    ]);

    final ytHome = results[0] as YtBrowsePage?;
    final ytCharts = results[1] as YtBrowsePage?;
    final curatedSections = results[2] as List<YtSection>;
    final admusifySections = results[3] as List<AdmusifySection>;
    final soundcloudTracks = results[4] as List<SoundcloudTrack>;

    // Merge sections
    var sections = <YtSection>[
      ...?ytHome?.sections,
      ...?ytCharts?.sections,
      ...curatedSections,
    ];

    // Tambah ADMUSIFY sections
    for (final adSection in admusifySections) {
      final items = adSection.songs.map(YtTrack.fromAdmusifySong).toList();
      if (items.isNotEmpty) {
        sections.add(YtSection(
          title: AdmusifyConstants.sectionLabels[adSection.key] ?? adSection.label,
          items: items,
        ));
      }
    }

    // Tambah SoundCloud Trending shelf
    if (soundcloudTracks.isNotEmpty) {
      final items = soundcloudTracks.map(YtTrack.fromSoundcloudTrack).toList();
      sections.add(YtSection(
        title: 'SoundCloud Trending',
        items: items,
      ));
    }

    // Dedupe section title & items
    sections = _dedupeSections(sections);

    // Playable-first ordering + minimal shelf target
    sections = _sortPlayableFirst(sections);

    // Target minimal 8-12 shelf beragam jika sumber sehat
    if (sections.length > 12) {
      sections = sections.take(12).toList();
    }

    final feed = HomeFeedPage(
      sections: sections,
      ytNextContinuation: ytHome?.nextContinuation,
      fromCache: false,
    );

    _cachedFeed = feed;
    _cacheTimestamp = DateTime.now();
    return feed;
  }

  /// Load more YTMusic home continuation (tanpa re-fetch ADMUSIFY/SoundCloud/curated).
  Future<HomeFeedPage> getMoreYtMusic(String continuation) async {
    final page = await _ytMusicApi.browsePage('FEmusic_home', continuation: continuation);
    final current = _cachedFeed;
    if (current == null) {
      return HomeFeedPage(sections: page.sections, ytNextContinuation: page.nextContinuation);
    }
    final mergedSections = _dedupeSections(<YtSection>[
      ...current.sections,
      ...page.sections,
    ]);
    return HomeFeedPage(
      sections: mergedSections,
      ytNextContinuation: page.nextContinuation,
      fromCache: false,
    );
  }

  // ===== Private fetch methods =====

  Future<YtBrowsePage> _fetchYtMusicHome() async {
    return _ytMusicApi.getHome();
  }

  Future<YtBrowsePage> _fetchYtMusicCharts() async {
    return _ytMusicApi.getCharts();
  }

  Future<List<YtSection>> _fetchCuratedSearches() async {
    final queries = <String>[
      'Lagu Populer Indonesia 2025',
      'Hits Internasional 2025',
      'Indie Indonesia',
      'Lo-fi Chill',
      'Koplo Viral',
    ];

    final pages = await Future.wait<YtSearchPage>(
      queries.map((q) => _ytMusicApi.searchPage(q, filter: 'songs')),
    );

    return pages.map((page) {
      final tracks = <YtTrack>[
        ...page.items,
        ...page.shelves.expand((shelf) => shelf.items),
      ].where((t) => t.hasVideoId).toList();
      final dedup = _dedupTracks(tracks);
      return YtSection(title: page.query, items: dedup);
    }).where((s) => s.items.isNotEmpty).toList();
  }

  Future<List<AdmusifySection>> _fetchAdmusifySections() async {
    return _admusifyApi.getHomeSections();
  }

  Future<List<SoundcloudTrack>> _fetchSoundcloudCharts() async {
    return _soundcloudApi.chartsTrending(limit: 10);
  }

  // Safe wrappers that return null/empty on error instead of throwing
  Future<YtBrowsePage?> _safeYtMusicHome() async {
    try {
      return await _fetchYtMusicHome();
    } catch (_) {
      return null;
    }
  }

  Future<YtBrowsePage?> _safeYtMusicCharts() async {
    try {
      return await _fetchYtMusicCharts();
    } catch (_) {
      return null;
    }
  }

  Future<List<YtSection>> _safeCuratedSearches() async {
    try {
      return await _fetchCuratedSearches();
    } catch (_) {
      return <YtSection>[];
    }
  }

  Future<List<AdmusifySection>> _safeAdmusifySections() async {
    try {
      return await _fetchAdmusifySections();
    } catch (_) {
      return <AdmusifySection>[];
    }
  }

  Future<List<SoundcloudTrack>> _safeSoundcloudCharts() async {
    try {
      return await _fetchSoundcloudCharts();
    } catch (_) {
      return <SoundcloudTrack>[];
    }
  }

  // ===== Dedupe & Sort helpers =====

  List<YtSection> _dedupeSections(List<YtSection> sections) {
    final seenTitles = <String>{};
    final seenItems = <String>{};
    final result = <YtSection>[];

    for (final section in sections) {
      final titleKey = section.title.trim().toLowerCase();
      if (titleKey.isEmpty || seenTitles.contains(titleKey)) continue;

      final items = <YtTrack>[];
      for (final item in section.items) {
        final key = _itemKey(item);
        if (key == null || !seenItems.add(key)) continue;
        items.add(item);
      }
      if (items.isEmpty) continue;
      seenTitles.add(titleKey);
      result.add(YtSection(title: section.title, items: items));
    }
    return result;
  }

  String? _itemKey(YtTrack item) {
    // Priority: videoId > source:sourceId > normalized title|subtitle
    if (item.videoId != null && item.videoId!.isNotEmpty) return 'yt:${item.videoId}';
    if (item.sourceId != null && item.sourceId!.isNotEmpty && item.source != null) {
      return '${item.source}:${item.sourceId}';
    }
    final key = '${item.title}|${item.subtitle}'.toLowerCase().trim();
    return key.isEmpty ? null : key;
  }

  List<YtTrack> _dedupTracks(List<YtTrack> tracks) {
    final seen = <String>{};
    final result = <YtTrack>[];
    for (final track in tracks) {
      final key = _itemKey(track);
      if (key == null || !seen.add(key)) continue;
      result.add(track);
    }
    return result;
  }

  List<YtSection> _sortPlayableFirst(List<YtSection> sections) {
    final playable = <YtSection>[];
    final other = <YtSection>[];
    for (final section in sections) {
      if (section.items.any((item) => item.isPlayable)) {
        playable.add(section);
      } else {
        other.add(section);
      }
    }
    return <YtSection>[...playable, ...other];
  }

  void dispose() {
    _admusifyApi.dispose();
    _soundcloudApi.dispose();
  }
}