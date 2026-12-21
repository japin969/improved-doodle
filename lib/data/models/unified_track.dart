import 'deezer_track.dart';
import 'yt_thumbnail.dart';
import 'yt_track.dart';

/// Model final untuk UI: hasil YTMusic (+ metadata Deezer kalau ada match).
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
  });

  bool get hasVideoId => videoId != null && videoId!.isNotEmpty;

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
      };
}
