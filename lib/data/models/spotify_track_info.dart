/// Info dari oEmbed/Embed Spotify (metadata only).
class SpotifyTrackInfo {
  final String id; // trackId 22-char atau 'spotify_track' fallback
  final String title;
  final String artist;
  final String duration; // "4:12"
  final int durationMs;
  final String? thumbnail; // dari oEmbed thumbnail_url
  final String spotifyUrl; // https://open.spotify.com/track/<id>

  const SpotifyTrackInfo({
    required this.id,
    required this.title,
    required this.artist,
    required this.duration,
    required this.durationMs,
    this.thumbnail,
    required this.spotifyUrl,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'artist': artist,
        'duration': duration,
        'durationMs': durationMs,
        'thumbnail': thumbnail,
        'spotifyUrl': spotifyUrl,
      };
}
