import 'package:youtube_explode_dart/youtube_explode_dart.dart';

import '../models/yt_audio_format.dart';
import '../models/yt_thumbnail.dart';

/// Hasil scraping stream data YouTube melalui youtube_explode_dart.
class YoutubeExplodeResult {
  final List<YtAudioFormat> audioFormats;
  final String? streamUrl;
  final String? title;
  final String? artist;
  final List<YtThumbnail> thumbnails;

  const YoutubeExplodeResult({
    required this.audioFormats,
    this.streamUrl,
    this.title,
    this.artist,
    this.thumbnails = const [],
  });
}

/// Scraper audio stream YouTube melalui youtube_explode_dart (HTML watch page
/// scraping + signature decipher + n-transform internal).
///
/// Tidak bergantung Innertube client version, tidak butuh server eksternal,
/// tidak butuh converter. Ini adalah "metode sendiri": scrape langsung dari
/// halaman watch YouTube.
class YoutubeExplodeScraper {
  final YoutubeExplode? _yt; // instance yang dibuat default constructor
  late final Future<List<YtAudioFormat>> Function(String videoId)
      _fetchFormats; // diinisialisasi di konstruktor

  YoutubeExplodeScraper({YoutubeExplode? yt})
      : _yt = yt ?? YoutubeExplode() {
    _fetchFormats = (id) async =>
        (await _yt!.videos.streams.getManifest(id)).audioOnly.map((s) {
              return YtAudioFormat(
                itag: s.tag,
                mimeType: 'audio/${s.container.name}',
                bitrate: s.bitrate.bitsPerSecond,
                audioQuality: s.qualityLabel,
                contentLength: s.size.totalBytes,
                url: s.url.toString(),
              );
            }).toList();
  }

  /// Untuk testing: injeksi fungsi fetch (mengembalikan List<YtAudioFormat>,
  /// tidak butuh instance YoutubeExplode atau AudioOnlyStreamInfo).
  YoutubeExplodeScraper.withFetch(this._fetchFormats) : _yt = null;

  void dispose() => _yt?.close();

  /// Return audio formats + metadata. Return null kalau semua gagal.
  Future<YoutubeExplodeResult?> fetchStreamData(String videoId) async {
    try {
      final formats = await _fetchFormats(videoId);
      if (formats.isEmpty) return null;

      // Sort: m4a dulu, lalu bitrate desc
      formats.sort((a, b) {
        if (a.isM4a && !b.isM4a) return -1;
        if (!a.isM4a && b.isM4a) return 1;
        return (b.bitrate ?? 0).compareTo(a.bitrate ?? 0);
      });

      String? title, artist;
      List<YtThumbnail> thumbs = const [];
      try {
        final video = await _yt?.videos.get(videoId);
        if (video != null) {
          title = video.title;
          artist = video.author;
          final bestUrl =
              video.thumbnails.maxResUrl ??
              video.thumbnails.highResUrl ??
              video.thumbnails.standardResUrl ??
              video.thumbnails.mediumResUrl ??
              video.thumbnails.lowResUrl;
          if (bestUrl != null && bestUrl.isNotEmpty) {
            thumbs = [YtThumbnail(url: bestUrl)];
          }
        }
      } catch (_) {
        // Metadata opsional — kalau gagal, tetap return formats.
      }

      return YoutubeExplodeResult(
        audioFormats: formats,
        streamUrl: formats.first.url,
        title: title,
        artist: artist,
        thumbnails: thumbs,
      );
    } catch (e) {
      return null;
    }
  }
}
