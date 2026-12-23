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

/// Model serbaguna untuk hasil parseMusicItem + multi-source (ADMUSIFY, SoundCloud, Spotify meta).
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

  // Multi-source fields (opsional, backward compatible)
  final String? source; // 'ytmusic' | 'admusify' | 'soundcloud' | 'spotify_meta'
  final String? sourceId; // ID di sumber asli (admusify song.id, soundcloud track.id)
  final String? sourceUrl; // URL sumber (soundcloud permalink, spotify URL)
  final String? albumName; // nama album
  final String? year; // tahun rilis
  final String? previewUrl; // METADATA ONLY - DILARANG diputar
  final String? genre; // genre (soundcloud)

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
    this.source,
    this.sourceId,
    this.sourceUrl,
    this.albumName,
    this.year,
    this.previewUrl,
    this.genre,
  });

  bool get hasVideoId => videoId != null && videoId!.isNotEmpty;

  /// Apakah track ini dari multi-source (non-YTMusic) dan memiliki sourceId.
  bool get isMultiSource => source != null && source != 'ytmusic' && sourceId != null && sourceId!.isNotEmpty;

  /// Apakah track ini playable langsung (punya videoId atau sourceId dengan source non-ytmusic).
  bool get isPlayable => hasVideoId || isMultiSource;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'videoId': videoId,
      'browseId': browseId,
      'playlistId': playlistId,
      'title': title,
      'subtitle': subtitle,
      'extra': extra,
      'durationText': durationText,
      'color': color,
      'artists': artists.map((YtArtistRef artist) => artist.toJson()).toList(),
      'album': album?.toJson(),
      'thumbnails': thumbnails.map((YtThumbnail thumb) => thumb.toJson()).toList(),
      'banner': banner,
    };

    // Hanya sertakan field opsional jika non-null (backward compatible)
    if (source != null) map['source'] = source;
    if (sourceId != null) map['sourceId'] = sourceId;
    if (sourceUrl != null) map['sourceUrl'] = sourceUrl;
    if (albumName != null) map['albumName'] = albumName;
    if (year != null) map['year'] = year;
    if (previewUrl != null) map['previewUrl'] = previewUrl;
    if (genre != null) map['genre'] = genre;

    return map;
  }

  /// Factory untuk membuat YtTrack dari AdmusifySong.
  factory YtTrack.fromAdmusifySong(dynamic song) {
    // song bisa AdmusifySong atau Map
    final id = song.id?.toString() ?? '';
    final title = song.title?.toString() ?? '';
    final artist = song.artist?.toString() ?? '';
    final album = song.album?.toString();
    final cover = song.cover?.toString();
    final duration = song.duration as int?;
    final year = song.year as int?;
    final preview = song.preview?.toString();

    final thumbnails = cover != null && cover.isNotEmpty
        ? <YtThumbnail>[YtThumbnail(url: cover)]
        : <YtThumbnail>[];

    final extraParts = <String>[];
    if (duration != null && duration > 0) {
      final m = duration ~/ 60;
      final s = duration % 60;
      extraParts.add('$m:${s.toString().padLeft(2, '0')}');
    }
    if (year != null && year > 0) extraParts.add(year.toString());
    final extra = extraParts.join(' · ');

    return YtTrack(
      source: 'admusify',
      sourceId: id,
      title: title,
      subtitle: artist,
      albumName: album,
      year: year?.toString(),
      previewUrl: preview,
      banner: cover,
      thumbnails: thumbnails,
      extra: extra.isEmpty ? null : extra,
      durationText: duration != null && duration > 0
          ? '${duration ~/ 60}:${(duration % 60).toString().padLeft(2, '0')}'
          : null,
    );
  }

  /// Factory untuk membuat YtTrack dari SoundcloudTrack.
  factory YtTrack.fromSoundcloudTrack(dynamic track) {
    final id = track.id.toString();
    final title = track.title?.toString() ?? '';
    final artist = track.username?.toString() ?? '';
    final durationSec = track.durationSeconds ?? 0;
    final genre = track.genre?.toString();
    final artwork = track.hdArtworkUrl;
    final permalink = track.permalinkUrl?.toString();

    final extra = durationSec > 0
        ? '${durationSec ~/ 60}:${(durationSec % 60).toString().padLeft(2, '0')}'
        : null;

    final thumbnails = artwork != null && artwork.isNotEmpty
        ? <YtThumbnail>[YtThumbnail(url: artwork)]
        : <YtThumbnail>[];

    return YtTrack(
      source: 'soundcloud',
      sourceId: id,
      sourceUrl: permalink,
      title: title,
      subtitle: artist,
      genre: genre,
      banner: artwork,
      thumbnails: thumbnails,
      extra: extra,
      durationText: extra,
    );
  }

  /// Factory untuk membuat YtTrack dari Spotify metadata (metadata only).
  factory YtTrack.fromSpotifyDetailTrack(dynamic track) {
    final id = track.id?.toString() ?? '';
    final title = track.title?.toString() ?? '';
    final artist = track.subtitle?.toString() ?? '';
    final durationSec = track.durationSeconds ?? 0;
    final preview = track.previewUrl?.toString();
    final url = track.url?.toString();

    final extra = durationSec > 0
        ? '${durationSec ~/ 60}:${(durationSec % 60).toString().padLeft(2, '0')}'
        : null;

    return YtTrack(
      source: 'spotify_meta',
      sourceId: id,
      sourceUrl: url,
      title: title,
      subtitle: artist,
      previewUrl: preview,
      extra: extra,
      durationText: extra,
    );
  }
}