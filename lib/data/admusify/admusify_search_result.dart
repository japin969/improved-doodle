/// Model lagu ADMUSIFY (dari search/section).
class AdmusifySong {
  final String id;
  final String title;
  final String artist;
  final String? album;
  final String? cover;
  final int? duration; // detik
  final int? year;
  final String? preview;
  final String? source;

  const AdmusifySong({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.cover,
    this.duration,
    this.year,
    this.preview,
    this.source,
  });

  factory AdmusifySong.fromJson(Map<String, dynamic> json) {
    return AdmusifySong(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      artist: json['artist'] as String? ?? '',
      album: json['album'] as String?,
      cover: json['cover'] as String?,
      duration: json['duration'] as int?,
      year: json['year'] as int?,
      preview: json['preview'] as String?,
      source: json['source'] as String?,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'artist': artist,
        if (album != null) 'album': album,
        if (cover != null) 'cover': cover,
        if (duration != null) 'duration': duration,
        if (year != null) 'year': year,
        if (preview != null) 'preview': preview,
        if (source != null) 'source': source,
      };
}

/// Model album ADMUSIFY.
class AdmusifyAlbum {
  final String id;
  final String title;
  final String artist;
  final String? cover;
  final int? year;
  final int? trackCount;

  const AdmusifyAlbum({
    required this.id,
    required this.title,
    required this.artist,
    this.cover,
    this.year,
    this.trackCount,
  });

  factory AdmusifyAlbum.fromJson(Map<String, dynamic> json) {
    return AdmusifyAlbum(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      artist: json['artist'] as String? ?? '',
      cover: json['cover'] as String?,
      year: json['year'] as int?,
      trackCount: json['trackCount'] as int?,
    );
  }
}

/// Model artis ADMUSIFY.
class AdmusifyArtist {
  final String id;
  final String name;
  final String? cover;
  final int? count;

  const AdmusifyArtist({
    required this.id,
    required this.name,
    this.cover,
    this.count,
  });

  factory AdmusifyArtist.fromJson(Map<String, dynamic> json) {
    return AdmusifyArtist(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      cover: json['cover'] as String?,
      count: json['count'] as int?,
    );
  }
}

/// Response search ADMUSIFY.
class AdmusifySearchResult {
  final String query;
  final List<AdmusifySong> songs;
  final List<AdmusifyAlbum> albums;
  final List<AdmusifyArtist> artists;
  final String? source;

  const AdmusifySearchResult({
    required this.query,
    required this.songs,
    required this.albums,
    required this.artists,
    this.source,
  });

  factory AdmusifySearchResult.fromJson(Map<String, dynamic> json) {
    return AdmusifySearchResult(
      query: json['query'] as String? ?? '',
      songs: (json['songs'] as List<dynamic>? ?? <dynamic>[])
          .map((e) => AdmusifySong.fromJson(e as Map<String, dynamic>))
          .toList(),
      albums: (json['albums'] as List<dynamic>? ?? <dynamic>[])
          .map((e) => AdmusifyAlbum.fromJson(e as Map<String, dynamic>))
          .toList(),
      artists: (json['artists'] as List<dynamic>? ?? <dynamic>[])
          .map((e) => AdmusifyArtist.fromJson(e as Map<String, dynamic>))
          .toList(),
      source: json['source'] as String?,
    );
  }
}