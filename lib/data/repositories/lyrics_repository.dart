import 'package:dio/dio.dart';

import 'package:jaylircy/data/admusify/admusify_api.dart';
import 'package:jaylircy/data/admusify/admusify_lyrics_result.dart';
import 'package:jaylircy/data/models/yt_lyrics.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';

/// Hasil lirik unified untuk UI.
class LyricsResult {
  final bool hasLyrics;
  final bool synced;
  final String? text;
  final List<YtLyricsLine>? lines;
  final String? source;

  const LyricsResult({
    required this.hasLyrics,
    this.synced = false,
    this.text,
    this.lines,
    this.source,
  });

  factory LyricsResult.fromYtLyrics(YtLyrics? lyrics, {String? source}) {
    if (lyrics == null) return const LyricsResult(hasLyrics: false);
    return LyricsResult(
      hasLyrics: true,
      synced: lyrics.synced,
      text: lyrics.text,
      lines: lyrics.lines,
      source: source ?? 'ytmusic',
    );
  }

  factory LyricsResult.fromAdmusify(AdmusifyLyricsResult result, {String? source}) {
    if (!result.found || result.lines.isEmpty) {
      if (result.text != null && result.text!.isNotEmpty) {
        return LyricsResult(
          hasLyrics: true,
          synced: false,
          text: result.text,
          source: source ?? 'admusify',
        );
      }
      return const LyricsResult(hasLyrics: false);
    }
    final lines = result.lines.map((l) => YtLyricsLine(
      text: l.text,
      startMs: l.t * 1000,
      endMs: (l.t + 5) * 1000, // approximate
    )).toList();
    return LyricsResult(
      hasLyrics: true,
      synced: result.synced,
      text: lines.map((l) => l.text).join('\n'),
      lines: lines,
      source: source ?? 'admusify',
    );
  }

  factory LyricsResult.fromLrclib(Map<String, dynamic> json) {
    final syncedLyrics = json['syncedLyrics'] as String?;
    final plainLyrics = json['plainLyrics'] as String?;

    if (syncedLyrics != null && syncedLyrics.isNotEmpty) {
      final lines = _parseLrc(syncedLyrics);
      return LyricsResult(
        hasLyrics: true,
        synced: true,
        text: syncedLyrics,
        lines: lines,
        source: 'lrclib',
      );
    }
    if (plainLyrics != null && plainLyrics.isNotEmpty) {
      return LyricsResult(
        hasLyrics: true,
        synced: false,
        text: plainLyrics,
        source: 'lrclib',
      );
    }
    return const LyricsResult(hasLyrics: false);
  }

  static List<YtLyricsLine> _parseLrc(String lrc) {
    final lines = <YtLyricsLine>[];
    final regex = RegExp(r'\[(\d+):(\d+(?:\.\d+)?)\](.*)');
    for (final match in regex.allMatches(lrc)) {
      final minutes = int.tryParse(match.group(1) ?? '0') ?? 0;
      final seconds = double.tryParse(match.group(2) ?? '0') ?? 0;
      final text = match.group(3)?.trim() ?? '';
      if (text.isEmpty) continue;
      final startMs = ((minutes * 60) + seconds).round() * 1000;
      lines.add(YtLyricsLine(
        text: text,
        startMs: startMs,
        endMs: startMs + 3000,
      ));
    }
    return lines;
  }
}

/// Repository lirik: chain YTMusic → ADMUSIFY → lrclib.
class LyricsRepository {
  LyricsRepository({
    YtMusicApi? ytMusicApi,
    AdmusifyApi? admusifyApi,
    Dio? dio,
  })  : _ytMusicApi = ytMusicApi ?? YtMusicApi(),
        _admusifyApi = admusifyApi ?? AdmusifyApi(),
        _dio = dio ?? Dio();

  final YtMusicApi _ytMusicApi;
  final AdmusifyApi _admusifyApi;
  final Dio _dio;

  /// Ambil lirik dengan fallback chain.
  Future<LyricsResult?> getLyrics({
    String? videoId,
    required String title,
    String? artist,
    String? album,
    int? durationSeconds,
  }) async {
    // 1. YTMusic lyrics (butuh videoId)
    if (videoId != null && videoId.isNotEmpty) {
      try {
        final result = await _ytMusicApi.getLyrics(videoId);
        if (result.hasLyrics && result.lyrics != null) {
          return LyricsResult.fromYtLyrics(result.lyrics, source: 'ytmusic');
        }
      } catch (_) {
        // Lanjut ke ADMUSIFY
      }
    }

    // 2. ADMUSIFY lyrics
    try {
      final result = await _admusifyApi.lyrics(
        title: title,
        artist: artist,
        album: album,
        duration: durationSeconds,
      );
      final lyricsResult = LyricsResult.fromAdmusify(result, source: 'admusify');
      if (lyricsResult.hasLyrics) return lyricsResult;
    } catch (_) {
      // Lanjut ke lrclib
    }

    // 3. lrclib fallback
    try {
      final queryParams = <String, String>{
        'track_name': title,
        if (artist != null) 'artist_name': artist,
      };
      final uri = Uri.https('lrclib.net', '/api/search', queryParams);
      final response = await _dio.getUri(uri);
      if (response.statusCode == 200) {
        final data = response.data as List<dynamic>;
        if (data.isNotEmpty) {
          return LyricsResult.fromLrclib(data.first as Map<String, dynamic>);
        }
      }
    } catch (_) {
      // Semua gagal
    }

    return null;
  }

  void dispose() {
    _admusifyApi.dispose();
    _dio.close();
  }
}