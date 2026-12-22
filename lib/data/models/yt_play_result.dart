import 'yt_audio_format.dart';
import 'yt_lyrics.dart';
import 'yt_section.dart';
import 'yt_thumbnail.dart';
import 'yt_track.dart';

/// Hasil playTrack: metadata, streamUrl, format audio, queue, related, lyrics.
class YtPlayResult {
  final String videoId;
  final String? title;
  final String? artist;
  final String? duration;
  final String? banner;
  final List<YtThumbnail> thumbnails;
  final String? streamUrl; // null kalau player gagal / tidak ada format
  final List<YtAudioFormat> audioFormats;
  final YtLyrics? lyrics;
  final List<YtTrack> queue; // current di index 0, lanjutnya next
  final List<YtSection> related;

  /// Diagnostik patch scrape (youtube_explode_dart primary + Innertube
  /// fallback): sumber yang menghasilkan streamUrl (null kalau semua gagal),
  /// jumlah format ciphered (signatureCipher tanpa url), apakah streamingData
  /// ada, dan daftar error per client (untuk tombol debug).
  final String? successfulSource;
  final int cipheredCount;
  final bool hasStreamingData;
  final List<String> debugErrors;

  const YtPlayResult({
    required this.videoId,
    this.title,
    this.artist,
    this.duration,
    this.banner,
    this.thumbnails = const <YtThumbnail>[],
    this.streamUrl,
    this.audioFormats = const <YtAudioFormat>[],
    this.lyrics,
    this.queue = const <YtTrack>[],
    this.related = const <YtSection>[],
    this.successfulSource,
    this.cipheredCount = 0,
    this.hasStreamingData = false,
    this.debugErrors = const <String>[],
  });

  bool get hasStream => streamUrl != null && streamUrl!.isNotEmpty;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'videoId': videoId,
        'title': title,
        'artist': artist,
        'duration': duration,
        'banner': banner,
        'thumbnails':
            thumbnails.map((YtThumbnail thumb) => thumb.toJson()).toList(),
        'streamUrl': streamUrl,
        'audioFormats': audioFormats
            .map((YtAudioFormat format) => format.toJson())
            .toList(),
        'lyrics': lyrics?.toJson(),
        'queue': queue.map((YtTrack item) => item.toJson()).toList(),
        'relatedCount': related.length,
        'successfulSource': successfulSource,
        'cipheredCount': cipheredCount,
        'hasStreamingData': hasStreamingData,
        'debugErrors': debugErrors,
      };
}
