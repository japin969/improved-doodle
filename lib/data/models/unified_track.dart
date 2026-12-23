import 'deezer_track.dart';
import 'yt_thumbnail.dart';
import 'yt_track.dart';

/// Model final untuk UI: hasil YTMusic (+ metadata Deezer kalau ada match) + multi-source (ADMUSIFY, SoundCloud, Spotify meta).
class UnifiedTrack {
  final String?
      videoId; // required untuk playback; null untuk album/artist/playlist item
  final String? browseId; // untuk album/artist/playlist
  final String? playlistId;
  final String title;
  final String artist; // flattened string, comma-joined atau dari Deezer
  final String? album;
  final String? duration; // "4:12"
  final int? durationSeconds;
  final String?
      thumbnail; // best URL (HD dari Deezer kalau enriched, atau YTMusic thumbnail)
  final List<YtThumbnail>
      ytThumbnails; // fallback list dari YTMusic (urut resolusi)
  final bool enriched; // true kalau dapat match dari Deezer
  final String? deezerId; // 'sp_12345' dari DeezerTrack.id
  final String? spotifyUrl; // URL search Spotify atau track URL
  final String? color; // dari musicNavigationButtonRenderer kalau ada

  // Multi-source fields (opsional, untuk ADMUSIFY/SoundCloud/Spotify meta search results)
  final String? source; // 'ytmusic' | 'admusify' | 'soundcloud' | 'spotify_meta'
  final String? sourceId; // ID di sumber asli
  final String? sourceUrl; // URL sumber (soundcloud permalink, spotify URL)
  final String? previewUrl; // METADATA ONLY - DILARANG diputar
  final String? genre; // genre (soundcloud)

  const UnifiedTrack({
    this.videoId,
    this.browseId,
    this.playlistId,
    required this.title,
    required this.artist,
    this.album,
    this.duration,
    this.durationSeconds,
    this.thumbnail,
    this.ytThumbnails = const <YtThumbnail>[],
    this.enriched = false,
    this.deezerId,
    this.spotifyUrl,
    this.color,
    this.source,
    this.sourceId,
    this.sourceUrl,
    this.previewUrl,
    this.genre,
  });

  bool get hasVideoId => videoId != null && videoId!.isNotEmpty;

  /// Apakah track ini dari multi-source (non-YTMusic) dan memiliki sourceId.
  bool get isMultiSource =>
      source != null && source != 'ytmusic' && sourceId != null && sourceId!.isNotEmpty;

  /// Apakah track ini playable langsung (punya videoId atau sourceId dengan source non-ytmusic).
  bool get isPlayable => hasVideoId || isMultiSource;

  /// Konversi dari YtTrack (belum di-enrich).
  factory UnifiedTrack.fromYtTrack(YtTrack yt) {
    final artistJoined = yt.artists.isNotEmpty
        ? yt.artists
            .map((YtArtistRef artist) => artist.name)
            .where((n) => n.isNotEmpty)
            .join(', ')
        : yt.subtitle;
    return UnifiedTrack(
      videoId: yt.videoId,
      browseId: yt.browseId,
      playlistId: yt.playlistId,
      title: yt.title,
      artist: artistJoined,
      album: yt.album?.name,
      duration: yt.extra,
      thumbnail: yt.banner ??
          (yt.thumbnails.isNotEmpty ? yt.thumbnails.last.url : null),
      ytThumbnails: yt.thumbnails,
      enriched: false,
      color: yt.color,
      source: yt.source,
      sourceId: yt.sourceId,
      sourceUrl: yt.sourceUrl,
      previewUrl: yt.previewUrl,
      genre: yt.genre,
    );
  }

  /// Return copy dengan metadata Deezer di-apply.
  /// Thumbnail Deezer menggantikan thumbnail default, tapi ytThumbnails tetap
  /// disimpan sebagai fallback.
  UnifiedTrack enrichedWith(DeezerTrack deezer) {
    return UnifiedTrack(
      videoId: videoId,
      browseId: browseId,
      playlistId: playlistId,
      title: title, // judul dari YTMusic tetap dipakai (yang dicari user)
      artist: deezer.artist.isNotEmpty ? deezer.artist : artist,
      album: deezer.album ?? album,
      duration: deezer.duration.isNotEmpty ? deezer.duration : duration,
      durationSeconds:
          deezer.durationSeconds > 0 ? deezer.durationSeconds : durationSeconds,
      thumbnail: deezer.thumbnail ?? thumbnail, // HD cover_big dari Deezer
      ytThumbnails: ytThumbnails,
      enriched: true,
      deezerId: deezer.id,
      spotifyUrl: deezer.spotifyUrl,
      color: color,
      source: source,
      sourceId: sourceId,
      sourceUrl: sourceUrl,
      previewUrl: previewUrl,
      genre: genre,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'videoId': videoId,
        'browseId': browseId,
        'playlistId': playlistId,
        'title': title,
        'artist': artist,
        'album': album,
        'duration': duration,
        'durationSeconds': durationSeconds,
        'thumbnail': thumbnail,
        'enriched': enriched,
        'deezerId': deezerId,
        'spotifyUrl': spotifyUrl,
        if (source != null) 'source': source,
        if (sourceId != null) 'sourceId': sourceId,
        if (sourceUrl != null) 'sourceUrl': sourceUrl,
        if (previewUrl != null) 'previewUrl': previewUrl,
        if (genre != null) 'genre': genre,
      };
}