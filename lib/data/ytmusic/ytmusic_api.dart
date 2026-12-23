import '../models/yt_album_result.dart';
import '../models/yt_audio_format.dart';
import '../models/yt_browse_page.dart';
import '../models/yt_artist_result.dart';
import '../models/yt_lyrics.dart';
import '../models/yt_lyrics_result.dart';
import '../models/yt_play_result.dart';
import '../models/yt_search_page.dart';
import '../models/yt_search_shelf.dart';
import '../models/yt_section.dart';
import '../models/yt_top_result.dart';
import '../models/yt_track.dart';
import '../models/yt_thumbnail.dart';
import '../models/yt_suggest_result.dart';
import '../repositories/fuzzy_match.dart';
import 'ytmusic_constants.dart';
import 'ytmusic_client.dart';
import 'ytmusic_parser.dart';
import 'youtube_explode_scraper.dart';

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

  /// Play satu track: fetch `next` + `player` paralel, lalu lyrics + related
  /// paralel. Kalau player gagal, return metadata/queue/related tanpa stream
  /// (streamUrl null) — tidak throw.
  ///
  /// Strategi scrape (patch): [YoutubeExplodeScraper] adalah PRIMARY (HTML
  /// watch page scraping, tidak bergantung Innertube client version). Kalau
  /// gagal, fallback ke Innertube clients dengan versi baru, satu per satu,
  /// berhenti di pertama yang dapat URL audio langsung.
  Future<YtPlayResult> playTrack(String videoId,
      {YoutubeExplodeScraper? scraper}) async {
    final nextBody = <String, dynamic>{
      'context': YtMusicConstants.webRemixContext(),
      'videoId': videoId,
      'isAudioOnly': true,
    };
    // 'next' selalu dibutuhkan untuk queue/lyrics/related; graceful kalau gagal.
    final nextData = await client
        .post('next', nextBody)
        .catchError((Object error) => <String, dynamic>{});

    // visitorData dari responseContext.next (dikirim ke semua request /player).
    final visitorData = _deep(nextData, const [
      'responseContext',
      'visitorData',
    ]) as String?;

    // Kandidat judul/artis dari `next` queue (digunakan fallback search kalau
    // semua client player gagal).
    final candidate = _extractCandidateFromNext(nextData);
    final candidateTitle = candidate['title'];
    final candidateArtist = candidate['artist'];

    // ===== PRIMARY: youtube_explode_dart (tanpa Innertube client version) =====
    final ytScraper = scraper ?? YoutubeExplodeScraper();
    YoutubeExplodeResult? ytResult;
    try {
      ytResult = await ytScraper.fetchStreamData(videoId).timeout(
            const Duration(seconds: 20),
          );
    } catch (_) {
      ytResult = null;
    }

    List<YtAudioFormat> audioFormats = <YtAudioFormat>[];
    final seenUrls = <String>{};
    String? streamUrl;
    String? successfulSource;
    int cipheredTotal = 0;
    bool hasStreamingData = false;
    final debugErrors = <String>[];
    Map<String, dynamic>? playerDataForMeta;

    if (ytResult != null && ytResult.streamUrl != null) {
      // Primary sukses — jangan panggil Innertube sama sekali.
      for (final f in ytResult.audioFormats) {
        if (seenUrls.add(f.url)) audioFormats.add(f);
      }
      streamUrl = ytResult.streamUrl;
      successfulSource = 'youtube_explode';
    } else {
      // Fallback Innertube clients (versi baru), satu per satu.
      final attempts = <_PlayerClient>[
        _PlayerClient(
          label: 'innertube_android',
          context: YtMusicConstants.androidContext(visitorData: visitorData),
          userAgent: YtMusicConstants.androidUserAgent,
          extraHeaders: <String, String>{
            ...YtMusicConstants.androidPlayerHeaders,
            if (visitorData != null) 'X-Goog-Visitor-Id': visitorData,
          },
        ),
        _PlayerClient(
          label: 'innertube_vr',
          context: YtMusicConstants.androidVrContext(visitorData: visitorData),
          userAgent: YtMusicConstants.androidVrUserAgent,
          extraHeaders: <String, String>{
            ...YtMusicConstants.androidVrPlayerHeaders,
            if (visitorData != null) 'X-Goog-Visitor-Id': visitorData,
          },
        ),
        _PlayerClient(
          label: 'innertube_ios',
          context: YtMusicConstants.iosContext(visitorData: visitorData),
          userAgent: YtMusicConstants.iosUserAgent,
          extraHeaders: <String, String>{
            ...YtMusicConstants.iosPlayerHeaders,
            if (visitorData != null) 'X-Goog-Visitor-Id': visitorData,
          },
        ),
        _PlayerClient(
          label: 'innertube_web',
          context: YtMusicConstants.webRemixContext(),
          userAgent: YtMusicConstants.defaultUserAgent,
          extraHeaders: const <String, String>{},
        ),
      ];

      for (final attempt in attempts) {
        final Map<String, dynamic> playerData;
        try {
          playerData = await client.post(
            'player',
            <String, dynamic>{
              'context': attempt.context,
              'videoId': videoId,
            },
            userAgent: attempt.userAgent,
            extraHeaders: attempt.extraHeaders,
          );
        } catch (e) {
          debugErrors.add(
            '${attempt.label}: ${e is YtMusicException ? e.message : e}',
          );
          continue;
        }
        playerDataForMeta = playerData;
        if (playerData.containsKey('streamingData')) hasStreamingData = true;

        final streaming = _asMap(playerData['streamingData']);
        final adaptive = _asList(streaming?['adaptiveFormats']) ?? <dynamic>[];
        final legacy = _asList(streaming?['formats']) ?? <dynamic>[];
        final adaptiveParsed = _extractAudioFormats(adaptive);
        // Pakai adaptiveFormats kalau ada entri audio (url ATAU cipered);
        // kalau tidak ada sama sekali, fallback ke formats (legacy).
        final parsed =
            (adaptiveParsed.formats.isNotEmpty || adaptiveParsed.ciphered > 0)
                ? adaptiveParsed
                : _extractAudioFormats(legacy);
        cipheredTotal += parsed.ciphered;
        for (final format in parsed.formats) {
          if (seenUrls.add(format.url)) audioFormats.add(format);
        }
        if (parsed.formats.isNotEmpty) {
          // Client pertama dengan URL langsung -> pilih stream & berhenti.
          streamUrl = _pickStreamUrl(parsed.formats);
          successfulSource = attempt.label;
          break;
        }
        // hanya cipered/tanpa url -> lanjut ke client berikutnya.
      }
    }

    // ===== RESILIENCE: search alternatif kalau semua client gagal =====
    if (streamUrl == null &&
        candidateTitle != null &&
        candidateArtist != null &&
        candidateTitle.isNotEmpty) {
      try {
        final sp = await searchPage(
          '$candidateTitle $candidateArtist',
          filter: 'songs',
        );
        final altVideoId = _findAltVideoId(sp, videoId, candidateTitle);
        if (altVideoId != null) {
          final ar = await ytScraper.fetchStreamData(altVideoId).timeout(
                const Duration(seconds: 20),
              );
          if (ar != null && ar.streamUrl != null) {
            for (final f in ar.audioFormats) {
              if (seenUrls.add(f.url)) audioFormats.add(f);
            }
            streamUrl = ar.streamUrl;
            successfulSource = 'youtube_explode_search_fallback';
            // Gunakan videoId alternatif agar playable.
            videoId = altVideoId;
          }
        }
      } catch (_) {
        // Search fallback gagal — biarkan streamUrl null, hasil tetap keluar.
      }
    }

    ytScraper.dispose();

    audioFormats.sort((a, b) {
      final rankCompare = _audioRank(a).compareTo(_audioRank(b));
      if (rankCompare != 0) return rankCompare;
      return (b.bitrate ?? 0).compareTo(a.bitrate ?? 0);
    });
    final pickedStreamUrl = streamUrl ?? _pickStreamUrl(audioFormats);

    final tabs = _asList(_deep(nextData, const [
          'contents',
          'singleColumnMusicWatchNextResultsRenderer',
          'tabbedRenderer',
          'watchNextTabbedResultsRenderer',
          'tabs',
        ])) ??
        <dynamic>[];

    final queue = <YtTrack>[];
    if (tabs.isNotEmpty) {
      final firstTab = _asMap(tabs[0]);
      final queueRenderer = firstTab == null
          ? null
          : _asMap(_deep(firstTab, const [
              'tabRenderer',
              'content',
              'musicQueueRenderer',
              'content',
              'playlistPanelRenderer',
            ]));
      for (final raw in _asList(queueRenderer?['contents']) ?? <dynamic>[]) {
        final item = _asMap(raw);
        final video =
            item == null ? null : _asMap(item['playlistPanelVideoRenderer']);
        if (video == null) continue;
        final thumbs = YtMusicParser.getThumbnails(video['thumbnail']);
        queue.add(YtTrack(
          videoId: video['videoId'] as String?,
          title: YtMusicParser.getText(video['title']),
          subtitle: YtMusicParser.getText(
            video['longBylineText'] ?? video['shortBylineText'],
          ),
          extra: YtMusicParser.getText(video['lengthText']),
          banner: YtMusicParser.pickBestBanner(thumbs),
          thumbnails: thumbs,
        ));
      }
    }

    final lyricsBrowseId = tabs.length > 1 ? _browseIdFromTab(tabs[1]) : null;
    final relatedBrowseId =
        (tabs.length > 3 ? _browseIdFromTab(tabs[3]) : null) ??
            (tabs.length > 2 ? _browseIdFromTab(tabs[2]) : null);

    final lyricsFuture = lyricsBrowseId != null
        ? _fetchLyricsByBrowseId(lyricsBrowseId).catchError(
            (Object error) => null,
          )
        : Future<YtLyrics?>.value(null);
    final relatedFuture = relatedBrowseId != null
        ? _fetchRelatedByBrowseId(relatedBrowseId).catchError(
            (Object error) => <YtSection>[],
          )
        : Future<List<YtSection>>.value(<YtSection>[]);

    final results2 = await Future.wait<Object?>([lyricsFuture, relatedFuture]);
    final lyrics = results2[0] == null ? null : results2[0] as YtLyrics;
    final related =
        results2[1] == null ? <YtSection>[] : results2[1] as List<YtSection>;

    final videoDetails = _asMap(playerDataForMeta?['videoDetails']);
    final currentTrack = queue.isNotEmpty ? queue[0] : null;
    final title = ytResult?.title ??
        (videoDetails?['title'] as String?) ??
        candidateTitle ??
        currentTrack?.title;
    final artist = ytResult?.artist ??
        (videoDetails?['author'] as String?) ??
        candidateArtist ??
        currentTrack?.subtitle;
    var duration = currentTrack?.extra;
    if ((duration == null || duration.isEmpty) && videoDetails != null) {
      final lengthSeconds = int.tryParse('${videoDetails['lengthSeconds']}');
      if (lengthSeconds != null && lengthSeconds > 0) {
        duration = '${lengthSeconds ~/ 60}:'
            '${(lengthSeconds % 60).toString().padLeft(2, '0')}';
      }
    }
    final vdThumbs = YtMusicParser.getThumbnails(videoDetails?['thumbnail']);
    final ytThumbs = ytResult?.thumbnails ?? const <YtThumbnail>[];
    final thumbs = ytThumbs.isNotEmpty
        ? ytThumbs
        : (vdThumbs.isNotEmpty
            ? vdThumbs
            : currentTrack?.thumbnails ?? const <YtThumbnail>[]);
    final banner = YtMusicParser.pickBestBanner(thumbs);

    return YtPlayResult(
      videoId: videoId,
      title: title,
      artist: artist,
      duration: duration,
      banner: banner,
      thumbnails: thumbs,
      streamUrl: pickedStreamUrl,
      audioFormats: audioFormats,
      lyrics: lyrics,
      queue: queue,
      related: related,
      successfulSource: successfulSource,
      cipheredCount: cipheredTotal,
      hasStreamingData: hasStreamingData,
      debugErrors: debugErrors,
    );
  }

  /// Ekstrak kandidat judul + artis dari queue track pertama di response `next`
  /// (digunakan fallback search kalau semua client player gagal).
  static Map<String, String?> _extractCandidateFromNext(
    Map<String, dynamic> nextData,
  ) {
    final tabs = _asList(_deep(nextData, const [
          'contents',
          'singleColumnMusicWatchNextResultsRenderer',
          'tabbedRenderer',
          'watchNextTabbedResultsRenderer',
          'tabs',
        ])) ??
        <dynamic>[];
    final firstTab = tabs.isNotEmpty ? _asMap(tabs[0]) : null;
    final queueRenderer = firstTab == null
        ? null
        : _asMap(_deep(firstTab, const [
            'tabRenderer',
            'content',
            'musicQueueRenderer',
            'content',
            'playlistPanelRenderer',
          ]));
    final firstItem = _asList(queueRenderer?['contents'])?.first;
    final firstItemMap = _asMap(firstItem);
    final firstVideo = firstItemMap == null
        ? null
        : _asMap(firstItemMap['playlistPanelVideoRenderer']);
    if (firstVideo == null) return <String, String?>{};
    return <String, String?>{
      'title': YtMusicParser.getText(firstVideo['title']),
      'artist': YtMusicParser.getText(
        firstVideo['longBylineText'] ?? firstVideo['shortBylineText'],
      ),
    };
  }

  /// Cari alternatif videoId dari hasil search yang beda dari asli dan
  /// judulnya cocok (contains dua arah atau similarity tinggi).
  /// Return null kalau tidak ada yang cocok.
  static String? _findAltVideoId(
    YtSearchPage page,
    String originalVideoId,
    String originalTitle,
  ) {
    final origLower = originalTitle.toLowerCase();
    for (final shelf in page.shelves) {
      final id = _pickAltFromItems(shelf.items, originalVideoId, origLower);
      if (id != null) return id;
    }
    return _pickAltFromItems(page.items, originalVideoId, origLower);
  }

  static String? _pickAltFromItems(
    List<YtTrack> items,
    String originalVideoId,
    String origLower,
  ) {
    for (final t in items) {
      final id = t.videoId;
      if (id == null || id.isEmpty || id == originalVideoId) continue;
      final title = t.title.toLowerCase();
      if (title.contains(origLower) || origLower.contains(title)) return id;
      if (FuzzyMatch.similarity(title, origLower) > 0.5) return id;
    }
    return null;
  }

  /// Ekstrak format audio (mimeType diawali `audio/`) dari daftar raw format.
  /// Format dengan `url` langsung -> [formats]; format ciphered
  /// (signatureCipher/cipher tanpa `url`) -> dihitung di [ciphered] (tidak
  /// dipakai sebagai stream, agar tidak crash).
  static ({List<YtAudioFormat> formats, int ciphered}) _extractAudioFormats(
    List<dynamic> rawFormats,
  ) {
    final formats = <YtAudioFormat>[];
    var ciphered = 0;
    for (final raw in rawFormats) {
      final format = _asMap(raw);
      if (format == null) continue;
      final mimeType = format['mimeType'] as String? ?? '';
      if (!mimeType.startsWith('audio/')) continue;
      final url = format['url'];
      if (url is String && url.isNotEmpty) {
        formats.add(YtAudioFormat(
          itag: (format['itag'] as num?)?.toInt(),
          mimeType: mimeType,
          bitrate: (format['bitrate'] as num?)?.toInt(),
          audioQuality: format['audioQuality'] as String?,
          contentLength: format['contentLength'] == null
              ? null
              : int.tryParse(format['contentLength'].toString()),
          url: url,
        ));
      } else {
        ciphered++;
      }
    }
    return (formats: formats, ciphered: ciphered);
  }

  /// Normalisasi browseId playlist/album: PL/RD/OL tanpa VL → prefix VL.
  String _normalizePlaylistBrowseId(String id) {
    if (id.startsWith('PL') || id.startsWith('RD') || id.startsWith('OL')) {
      if (!id.startsWith('VL')) return 'VL$id';
    }
    return id;
  }

  String? _textOrNull(dynamic value) {
    final text = YtMusicParser.getText(value);
    return text.isEmpty ? null : text;
  }

  /// Playlist/album (page-based). Caller mengulang dengan continuation
  /// (tanpa browseId) untuk infinite scroll.
  Future<YtAlbumResult> getPlaylistOrAlbum(
    String browseId, {
    String? continuation,
  }) async {
    final normalizedId =
        continuation == null ? _normalizePlaylistBrowseId(browseId) : browseId;
    final body = <String, dynamic>{
      'context': YtMusicConstants.webRemixContext(),
    };
    if (continuation != null) {
      body['continuation'] = continuation;
    } else {
      body['browseId'] = normalizedId;
    }

    final data = await client.post('browse', body);

    if (continuation != null) {
      final continuationContents = _asMap(data['continuationContents']);
      if (continuationContents == null) {
        return YtAlbumResult(browseId: browseId);
      }

      final playlistShelfContinuation =
          _asMap(continuationContents['musicPlaylistShelfContinuation']);
      if (playlistShelfContinuation != null) {
        final tracks = <YtTrack>[];
        for (final raw
            in _asList(playlistShelfContinuation['contents']) ?? <dynamic>[]) {
          final item = YtMusicParser.parseMusicItem(raw);
          if (item != null) tracks.add(item);
        }
        return YtAlbumResult(
          browseId: browseId,
          tracks: tracks,
          nextContinuation: _extractContinuation(playlistShelfContinuation),
        );
      }

      final sectionListContinuation =
          _asMap(continuationContents['sectionListContinuation']);
      if (sectionListContinuation != null) {
        final sections = YtMusicParser.parseShelvesFromContents(
          _asList(sectionListContinuation['contents']) ?? <dynamic>[],
        );
        final tracks = <YtTrack>[];
        for (final section in sections) {
          tracks.addAll(section.items);
        }
        return YtAlbumResult(
          browseId: browseId,
          tracks: tracks,
          nextContinuation: _extractContinuation(sectionListContinuation),
        );
      }

      return YtAlbumResult(browseId: browseId);
    }

    final header = _asMap(_deep(data, const [
          'contents',
          'twoColumnBrowseResultsRenderer',
          'tabs',
          '0',
          'tabRenderer',
          'content',
          'sectionListRenderer',
          'contents',
          '0',
          'musicResponsiveHeaderRenderer',
        ])) ??
        _asMap(_deep(data, const ['header', 'musicDetailHeaderRenderer'])) ??
        _asMap(_deep(data, const [
          'header',
          'musicEditablePlaylistDetailHeaderRenderer',
          'header',
          'musicDetailHeaderRenderer',
        ]));

    final title = YtMusicParser.getText(header?['title']);
    final subtitle = YtMusicParser.getText(header?['subtitle']);
    final secondSubtitle = YtMusicParser.getText(header?['secondSubtitle']);
    final description = YtMusicParser.getText(
      _asMap(_asMap(header?['description'])?['musicDescriptionShelfRenderer'])?[
              'description'] ??
          header?['description'],
    );
    final thumbs = YtMusicParser.getThumbnails(header?['thumbnail']);
    final bgThumbs = YtMusicParser.getThumbnails(data['background']);

    final listSections = _asList(_deep(data, const [
          'contents',
          'twoColumnBrowseResultsRenderer',
          'secondaryContents',
          'sectionListRenderer',
          'contents',
        ])) ??
        _asList(_deep(data, const [
          'contents',
          'singleColumnBrowseResultsRenderer',
          'tabs',
          '0',
          'tabRenderer',
          'content',
          'sectionListRenderer',
          'contents',
        ])) ??
        <dynamic>[];

    final tracks = <YtTrack>[];
    String? nextContinuation;
    for (final section in listSections) {
      final sectionMap = _asMap(section);
      if (sectionMap == null) continue;
      final shelf = _asMap(sectionMap['musicPlaylistShelfRenderer']) ??
          _asMap(sectionMap['musicShelfRenderer']);
      if (shelf == null) continue;
      for (final raw in _asList(shelf['contents']) ?? <dynamic>[]) {
        final item = YtMusicParser.parseMusicItem(raw);
        if (item != null) tracks.add(item);
      }
      nextContinuation ??= _extractContinuation(shelf);
    }

    return YtAlbumResult(
      browseId: browseId,
      title: title,
      subtitle: subtitle,
      secondSubtitle: secondSubtitle,
      description: description,
      banner: YtMusicParser.pickBestBanner(thumbs),
      backgroundBanner: YtMusicParser.pickBestBanner(bgThumbs),
      thumbnails: thumbs,
      tracks: tracks,
      nextContinuation: nextContinuation,
    );
  }

  /// Artist (header + sections).
  Future<YtArtistResult> getArtist(String browseId) async {
    final data = await client.post('browse', <String, dynamic>{
      'context': YtMusicConstants.webRemixContext(),
      'browseId': browseId,
    });

    final header = _asMap(data['header']);
    final headerMap = _asMap(header?['musicImmersiveHeaderRenderer']) ??
        _asMap(header?['musicVisualHeaderRenderer']);

    final bannerThumbs = YtMusicParser.getThumbnails(headerMap?['thumbnail']);
    final avatarThumbs =
        YtMusicParser.getThumbnails(headerMap?['foregroundThumbnail']);

    final sectionsRaw = _asList(_deep(data, const [
          'contents',
          'singleColumnBrowseResultsRenderer',
          'tabs',
          '0',
          'tabRenderer',
          'content',
          'sectionListRenderer',
          'contents',
        ])) ??
        <dynamic>[];
    final sections = YtMusicParser.parseShelvesFromContents(sectionsRaw);

    final subscriptionButton = _asMap(headerMap?['subscriptionButton']);
    final subscribeButtonRenderer =
        _asMap(subscriptionButton?['subscribeButtonRenderer']);
    final subscriberCountText =
        _asMap(subscribeButtonRenderer?['subscriberCountText']);

    return YtArtistResult(
      browseId: browseId,
      name: _textOrNull(headerMap?['title']),
      subscribers: _textOrNull(subscriberCountText),
      monthlyListeners: _textOrNull(headerMap?['monthlyListenerCount']),
      description: _textOrNull(headerMap?['description']),
      shuffleId: _asMap(
              _asMap(_asMap(headerMap?['playButton'])?['buttonRenderer'])?[
                  'navigationEndpoint'])?['watchEndpoint']?['playlistId']
          as String?,
      radioId: _asMap(_asMap(
              _asMap(headerMap?['startRadioButton'])?['buttonRenderer'])?[
          'navigationEndpoint'])?['watchEndpoint']?['playlistId'] as String?,
      banner: YtMusicParser.pickBestBanner(bannerThumbs),
      bannerThumbnails: bannerThumbs,
      avatar: avatarThumbs.isEmpty
          ? null
          : YtMusicParser.pickBestBanner(avatarThumbs),
      avatarThumbnails: avatarThumbs,
      sections: sections,
    );
  }

  /// Lyrics standalone: next (tab lyrics) → browse lyrics.
  /// Next gagal akan throw (bukan graceful seperti playTrack).
  Future<YtLyricsResult> getLyrics(String videoId) async {
    final nextData = await client.post('next', <String, dynamic>{
      'context': YtMusicConstants.webRemixContext(),
      'videoId': videoId,
      'isAudioOnly': true,
    });
    final tabs = _asList(_deep(nextData, const [
          'contents',
          'singleColumnMusicWatchNextResultsRenderer',
          'tabbedRenderer',
          'watchNextTabbedResultsRenderer',
          'tabs',
        ])) ??
        <dynamic>[];

    dynamic current;
    if (tabs.isNotEmpty) {
      final firstTab = _asMap(tabs[0]);
      current = firstTab == null
          ? null
          : _asMap(_deep(firstTab, const [
              'tabRenderer',
              'content',
              'musicQueueRenderer',
              'content',
              'playlistPanelRenderer',
              'contents',
              '0',
              'playlistPanelVideoRenderer',
            ]));
    }

    final lyricsBrowseId = tabs.length > 1 ? _browseIdFromTab(tabs[1]) : null;

    final thumbs = YtMusicParser.getThumbnails(current?['thumbnail']);
    final titleText = YtMusicParser.getText(current?['title']);
    final artistText = YtMusicParser.getText(
      current?['longBylineText'] ?? current?['shortBylineText'],
    );

    YtLyrics? lyrics;
    if (lyricsBrowseId != null) {
      lyrics = await _fetchLyricsByBrowseId(lyricsBrowseId);
    }

    return YtLyricsResult(
      videoId: videoId,
      title: titleText.isEmpty ? null : titleText,
      artist: artistText.isEmpty ? null : artistText,
      banner: YtMusicParser.pickBestBanner(thumbs),
      hasLyrics: lyrics != null,
      lyrics: lyrics,
    );
  }

  String? _browseIdFromTab(dynamic tab) {
    final tabMap = _asMap(tab);
    if (tabMap == null) return null;
    final endpoint = _asMap(_asMap(tabMap['tabRenderer'])?['endpoint']);
    return _asMap(endpoint?['browseEndpoint'])?['browseId'] as String?;
  }

  static int _audioRank(YtAudioFormat format) {
    if (format.isM4a) return 0;
    if (format.isWebm) return 1;
    return 2;
  }

  String? _pickStreamUrl(List<YtAudioFormat> formats) {
    if (formats.isEmpty) return null;
    final m4a = formats.where((YtAudioFormat f) => f.isM4a).toList()
      ..sort((a, b) => (b.bitrate ?? 0).compareTo(a.bitrate ?? 0));
    if (m4a.isNotEmpty) return m4a.first.url;
    final webm = formats.where((YtAudioFormat f) => f.isWebm).toList()
      ..sort((a, b) => (b.bitrate ?? 0).compareTo(a.bitrate ?? 0));
    if (webm.isNotEmpty) return webm.first.url;
    final sorted = [...formats]..sort(
        (a, b) => (b.bitrate ?? 0).compareTo(a.bitrate ?? 0),
      );
    return sorted.first.url;
  }

  Future<YtLyrics?> _fetchLyricsByBrowseId(String browseId) async {
    final data = await client.post('browse', <String, dynamic>{
      'context': YtMusicConstants.webRemixContext(),
      'browseId': browseId,
    });
    final sectionList = _asMap(
      _deep(data, const ['contents', 'sectionListRenderer']),
    );
    final sections = _asList(sectionList?['contents']) ?? <dynamic>[];
    if (sections.isEmpty) return null;
    final section = _asMap(sections[0]);
    if (section == null) return null;

    final description = _asMap(section['musicDescriptionShelfRenderer']);
    if (description != null) {
      return YtLyrics(
        browseId: browseId,
        synced: false,
        text: YtMusicParser.getText(description['description']),
        source: YtMusicParser.getText(description['footer']),
      );
    }

    final timed = _asMap(section['musicTimedLyricsRenderer']);
    if (timed != null) {
      final lines = <YtLyricsLine>[];
      for (final raw in _asList(timed['timedLyricsData']) ?? <dynamic>[]) {
        final line = _asMap(raw);
        if (line == null) continue;
        final cue = _asMap(line['cueRange']);
        lines.add(YtLyricsLine(
          text: line['lyricLine'] is String ? line['lyricLine'] as String : '',
          startMs: int.tryParse(
                cue?['startTimeMilliseconds']?.toString() ?? '0',
              ) ??
              0,
          endMs: int.tryParse(
                cue?['endTimeMilliseconds']?.toString() ?? '0',
              ) ??
              0,
        ));
      }
      return YtLyrics(
        browseId: browseId,
        synced: true,
        text: lines.map((YtLyricsLine line) => line.text).join('\n'),
        lines: lines,
        source: YtMusicParser.getText(timed['sourceMessage']),
      );
    }

    return null;
  }

  Future<List<YtSection>> _fetchRelatedByBrowseId(String browseId) async {
    final data = await client.post('browse', <String, dynamic>{
      'context': YtMusicConstants.webRemixContext(),
      'browseId': browseId,
    });
    final sectionList = _asMap(
      _deep(data, const ['contents', 'sectionListRenderer']),
    );
    final contents = _asList(sectionList?['contents']) ?? <dynamic>[];
    return YtMusicParser.parseShelvesFromContents(contents);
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

/// Klien player untuk fallback multi-client (patch Fase 4+8).
class _PlayerClient {
  const _PlayerClient({
    required this.label,
    required this.context,
    required this.userAgent,
    required this.extraHeaders,
  });

  final String label;
  final Map<String, dynamic> context;
  final String userAgent;
  final Map<String, String> extraHeaders;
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
