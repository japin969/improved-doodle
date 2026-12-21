/// Track hasil metadata Deezer/iTunes (metadata only — previewUrl tidak
/// dipakai untuk playback).
class DeezerTrack {
  final String id; // 'sp_<deezerId>' atau 'sp_<itunesTrackId>'
  final String title;
  final String artist;
  final String? album;
  final String duration; // "4:12"
  final int durationSeconds;
  final String? thumbnail; // cover_big (500x500) atau artworkUrl100→600x600
  final String? previewUrl; // JANGAN dipakai untuk playback (hanya metadata)
  final String spotifyUrl; // https://open.spotify.com/search/<encoded>
  final String source; // 'deezer' | 'itunes'
  final String? releaseDate; // opsional, dari iTunes 'YYYY-MM-DD'

  const DeezerTrack({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    required this.duration,
    required this.durationSeconds,
    this.thumbnail,
    this.previewUrl,
    required this.spotifyUrl,
    required this.source,
    this.releaseDate,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'artist': artist,
        'album': album,
        'duration': duration,
        'durationSeconds': durationSeconds,
        'thumbnail': thumbnail,
        'spotifyUrl': spotifyUrl,
        'source': source,
        'releaseDate': releaseDate,
      };
}
