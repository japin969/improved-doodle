import 'yt_thumbnail.dart';

class YtArtistRef {
  final String name;
  final String? browseId;

  const YtArtistRef({required this.name, this.browseId});

  Map<String, dynamic> toJson() => {'name': name, 'browseId': browseId};
}

class YtAlbumRef {
  final String name;
  final String? browseId;

  const YtAlbumRef({required this.name, this.browseId});

  Map<String, dynamic> toJson() => {'name': name, 'browseId': browseId};
}

/// Model serbaguna untuk hasil parseMusicItem.
class YtTrack {
  final String? videoId;
  final String? browseId;
  final String? playlistId;
  final String title;
  final String subtitle;
  final String? extra;
  final String? durationText;
  final String? color;
  final List<YtArtistRef> artists;
  final YtAlbumRef? album;
  final List<YtThumbnail> thumbnails;
  final String? banner;

  const YtTrack({
    this.videoId,
    this.browseId,
    this.playlistId,
    required this.title,
    this.subtitle = '',
    this.extra,
    this.durationText,
    this.color,
    this.artists = const <YtArtistRef>[],
    this.album,
    this.thumbnails = const <YtThumbnail>[],
    this.banner,
  });

  bool get hasVideoId => videoId != null && videoId!.isNotEmpty;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'videoId': videoId,
        'browseId': browseId,
        'playlistId': playlistId,
        'title': title,
        'subtitle': subtitle,
        'extra': extra,
        'durationText': durationText,
        'color': color,
        'artists':
            artists.map((YtArtistRef artist) => artist.toJson()).toList(),
        'album': album?.toJson(),
        'thumbnails':
            thumbnails.map((YtThumbnail thumb) => thumb.toJson()).toList(),
        'banner': banner,
      };
}
