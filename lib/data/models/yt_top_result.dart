import 'yt_thumbnail.dart';

/// Hasil utama (top result) dari response search YouTube Music.
class YtTopResult {
  final String title;
  final String subtitle;
  final String? browseId;
  final String? videoId;
  final String? banner;
  final List<YtThumbnail> thumbnails;

  const YtTopResult({
    required this.title,
    required this.subtitle,
    this.browseId,
    this.videoId,
    this.banner,
    this.thumbnails = const <YtThumbnail>[],
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title,
        'subtitle': subtitle,
        'browseId': browseId,
        'videoId': videoId,
        'banner': banner,
        'thumbnails':
            thumbnails.map((YtThumbnail thumb) => thumb.toJson()).toList(),
      };
}
