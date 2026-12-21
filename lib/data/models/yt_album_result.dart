import 'yt_thumbnail.dart';
import 'yt_track.dart';

/// Hasil playlist/album dari browse (page-based + continuation).
class YtAlbumResult {
  final String browseId;
  final String? title;
  final String? subtitle;
  final String? secondSubtitle;
  final String? description;
  final String? banner;
  final String? backgroundBanner;
  final List<YtThumbnail> thumbnails;
  final List<YtTrack> tracks;
  final String? nextContinuation;

  const YtAlbumResult({
    required this.browseId,
    this.title,
    this.subtitle,
    this.secondSubtitle,
    this.description,
    this.banner,
    this.backgroundBanner,
    this.thumbnails = const <YtThumbnail>[],
    this.tracks = const <YtTrack>[],
    this.nextContinuation,
  });

  bool get hasMore => nextContinuation != null && nextContinuation!.isNotEmpty;

  int get totalTracks => tracks.length;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'browseId': browseId,
        'title': title,
        'subtitle': subtitle,
        'secondSubtitle': secondSubtitle,
        'description': description,
        'banner': banner,
        'backgroundBanner': backgroundBanner,
        'thumbnails':
            thumbnails.map((YtThumbnail thumb) => thumb.toJson()).toList(),
        'tracks': tracks.map((YtTrack track) => track.toJson()).toList(),
        'nextContinuation': nextContinuation,
      };
}
