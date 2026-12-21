import 'yt_lyrics.dart';

/// Hasil lyrics standalone (metadata + lyrics).
class YtLyricsResult {
  final String videoId;
  final String? title;
  final String? artist;
  final String? banner;
  final bool hasLyrics;
  final YtLyrics? lyrics;

  const YtLyricsResult({
    required this.videoId,
    this.title,
    this.artist,
    this.banner,
    required this.hasLyrics,
    this.lyrics,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'videoId': videoId,
        'title': title,
        'artist': artist,
        'banner': banner,
        'hasLyrics': hasLyrics,
        'lyrics': lyrics?.toJson(),
      };
}
