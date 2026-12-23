/// Model hasil search desktop Spotify.
class SpotifyWebSearchItem {
  final String id;
  final String type; // track, artist, album, playlist
  final String title;
  final String subtitle;
  final String? cover;
  final String uri;
  final String url;

  const SpotifyWebSearchItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    this.cover,
    required this.uri,
    required this.url,
  });

  factory SpotifyWebSearchItem.fromJson(Map<String, dynamic> json) {
    final data = json['item'] as Map<String, dynamic>? ??
        json['data'] as Map<String, dynamic>? ??
        json;

    final id = data['id'] as String? ?? '';
    final type = data['__typename'] as String? ??
        (data['uri'] as String?)?.split(':').first ??
        'unknown';
    final title = data['name'] as String? ??
        data['title'] as String? ??
        (data['profile'] as Map<String, dynamic>?)?['name'] as String? ??
        '';
    final artists = (data['artists'] as List<dynamic>?) ?? <dynamic>[];
    final subtitle = artists.isNotEmpty
        ? (artists.first as Map<String, dynamic>)['name'] as String? ?? ''
        : '';
    final cover = _deep(data, const ['coverArt', 'sources', '0', 'url']) as String? ??
        _deep(data, const ['visualIdentity', 'image', '0', 'url']) as String? ??
        _deep(data, const ['images', '0', 'url']) as String?;
    final uri = data['uri'] as String? ?? '';
    final url = 'https://open.spotify.com/$type/$id';

    return SpotifyWebSearchItem(
      id: id,
      type: type,
      title: title,
      subtitle: subtitle,
      cover: cover,
      uri: uri,
      url: url,
    );
  }

  static dynamic _deep(dynamic root, List<String> path) {
    dynamic current = root;
    for (final key in path) {
      if (current is Map) {
        current = current[key];
      } else if (current is List) {
        final index = int.tryParse(key);
        current = index == null || index < 0 || index >= current.length ? null : current[index];
      } else {
        return null;
      }
    }
    return current;
  }
}

/// Result search desktop Spotify.
class SpotifyWebSearchResult {
  final List<SpotifyWebSearchItem> tracks;
  final List<SpotifyWebSearchItem> artists;
  final List<SpotifyWebSearchItem> albums;
  final List<SpotifyWebSearchItem> playlists;

  const SpotifyWebSearchResult({
    required this.tracks,
    required this.artists,
    required this.albums,
    required this.playlists,
  });

  factory SpotifyWebSearchResult.fromJson(Map<String, dynamic> json) {
    final tracksV2 = _deep(json, const ['tracksV2', 'items']) as List<dynamic>? ?? <dynamic>[];
    final artistsItems = _deep(json, const ['artists', 'items']) as List<dynamic>? ?? <dynamic>[];
    final albumsV2 = _deep(json, const ['albumsV2', 'items']) as List<dynamic>? ?? <dynamic>[];
    final playlistsItems = _deep(json, const ['playlists', 'items']) as List<dynamic>? ?? <dynamic>[];

    return SpotifyWebSearchResult(
      tracks: tracksV2.map((e) => SpotifyWebSearchItem.fromJson(e as Map<String, dynamic>)).toList(),
      artists: artistsItems.map((e) => SpotifyWebSearchItem.fromJson(e as Map<String, dynamic>)).toList(),
      albums: albumsV2.map((e) => SpotifyWebSearchItem.fromJson(e as Map<String, dynamic>)).toList(),
      playlists: playlistsItems.map((e) => SpotifyWebSearchItem.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  factory SpotifyWebSearchResult.empty() {
    return const SpotifyWebSearchResult(
      tracks: <SpotifyWebSearchItem>[],
      artists: <SpotifyWebSearchItem>[],
      albums: <SpotifyWebSearchItem>[],
      playlists: <SpotifyWebSearchItem>[],
    );
  }

  static dynamic _deep(dynamic root, List<String> path) {
    dynamic current = root;
    for (final key in path) {
      if (current is Map) {
        current = current[key];
      } else if (current is List) {
        final index = int.tryParse(key);
        current = index == null || index < 0 || index >= current.length ? null : current[index];
      } else {
        return null;
      }
    }
    return current;
  }
}