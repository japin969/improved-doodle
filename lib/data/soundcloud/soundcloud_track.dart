/// Model track SoundCloud.
class SoundcloudTrack {
  final int id;
  final String title;
  final String username; // user.username
  final int durationMs; // durasi dalam ms
  final String? genre;
  final int? playbackCount;
  final int? likesCount;
  final String? artworkUrl;
  final String? userAvatarUrl;
  final String permalinkUrl;

  const SoundcloudTrack({
    required this.id,
    required this.title,
    required this.username,
    required this.durationMs,
    this.genre,
    this.playbackCount,
    this.likesCount,
    this.artworkUrl,
    this.userAvatarUrl,
    required this.permalinkUrl,
  });

  factory SoundcloudTrack.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>? ?? {};
    return SoundcloudTrack(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      username: user['username'] as String? ?? '',
      durationMs: json['duration'] as int? ?? 0,
      genre: json['genre'] as String?,
      playbackCount: json['playback_count'] as int?,
      likesCount: json['likes_count'] as int?,
      artworkUrl: json['artwork_url'] as String?,
      userAvatarUrl: user['avatar_url'] as String?,
      permalinkUrl: json['permalink_url'] as String? ?? '',
    );
  }

  /// Durasi dalam detik.
  int get durationSeconds => (durationMs / 1000).round();

  /// Cover art HD: ganti -large ke -t500x500 jika ada.
  String? get hdArtworkUrl {
    if (artworkUrl == null) return userAvatarUrl;
    String url = artworkUrl!;
    if (url.contains('-large')) {
      url = url.replaceAll('-large', '-t500x500');
    }
    return url;
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'username': username,
        'durationMs': durationMs,
        if (genre != null) 'genre': genre,
        if (playbackCount != null) 'playbackCount': playbackCount,
        if (likesCount != null) 'likesCount': likesCount,
        if (artworkUrl != null) 'artworkUrl': artworkUrl,
        if (userAvatarUrl != null) 'userAvatarUrl': userAvatarUrl,
        'permalinkUrl': permalinkUrl,
      };
}

/// Hasil search SoundCloud.
class SoundcloudSearchResult {
  final List<SoundcloudTrack> tracks;

  const SoundcloudSearchResult({required this.tracks});

  factory SoundcloudSearchResult.fromJson(Map<String, dynamic> json) {
    final collection = json['collection'] as List<dynamic>? ?? <dynamic>[];
    return SoundcloudSearchResult(
      tracks: collection
          .map((e) => SoundcloudTrack.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}