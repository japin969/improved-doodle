import 'dart:convert';

/// Model detail Spotify (track/album/playlist/artist) dari embed page.
class SpotifyDetail {
  final String id;
  final String type;
  final String title;
  final String subtitle;
  final List<String> artists;
  final String releaseDate;
  final int durationSeconds;
  final bool isExplicit;
  final String cover;
  final List<SpotifyDetailTrack> trackList;
  final String spotifyUrl;

  const SpotifyDetail({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.artists,
    required this.releaseDate,
    required this.durationSeconds,
    required this.isExplicit,
    required this.cover,
    required this.trackList,
    required this.spotifyUrl,
  });

  factory SpotifyDetail.fromJson(Map<String, dynamic> json, {required String type, required String id}) {
    final title = (json['title'] as String?) ?? (json['name'] as String?) ?? '';
    final subtitle = (json['subtitle'] as String?) ?? '';
    final artistsRaw = (json['artists'] as List<dynamic>?) ?? <dynamic>[];
    final artists = artistsRaw.map((a) => (a as Map<String, dynamic>)['name'] as String? ?? '').where((n) => n.isNotEmpty).toList();

    final releaseDate = _deep(json, const ['releaseDate', 'isoString']) as String? ?? '';
    final durationMs = (json['duration'] as num?)?.toInt() ?? 0;
    final isExplicit = json['isExplicit'] == true;
    final cover = _deep(json, const ['visualIdentity', 'image', '0', 'url']) as String? ?? '';

    final trackListRaw = (json['trackList'] as List<dynamic>?) ?? <dynamic>[];
    final trackList = trackListRaw.map((t) => SpotifyDetailTrack.fromJson(t as Map<String, dynamic>)).toList();

    return SpotifyDetail(
      id: id,
      type: type,
      title: title,
      subtitle: subtitle,
      artists: artists,
      releaseDate: releaseDate,
      durationSeconds: (durationMs / 1000).round(),
      isExplicit: isExplicit,
      cover: cover,
      trackList: trackList,
      spotifyUrl: 'https://open.spotify.com/$type/$id',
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

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'type': type,
        'title': title,
        'subtitle': subtitle,
        'artists': artists,
        'releaseDate': releaseDate,
        'durationSeconds': durationSeconds,
        'isExplicit': isExplicit,
        'cover': cover,
        'trackList': trackList.map((t) => t.toJson()).toList(),
        'spotifyUrl': spotifyUrl,
      };
}

/// Track item dalam album/playlist detail.
class SpotifyDetailTrack {
  final String id;
  final String title;
  final String subtitle;
  final int durationSeconds;
  final String previewUrl; // METADATA ONLY - DILARANG diputar
  final String url;

  const SpotifyDetailTrack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.durationSeconds,
    required this.previewUrl,
    required this.url,
  });

  factory SpotifyDetailTrack.fromJson(Map<String, dynamic> json) {
    final track = json['track'] as Map<String, dynamic>? ?? json;
    final id = track['id'] as String? ?? '';
    final title = track['name'] as String? ?? track['title'] as String? ?? '';
    final artists = (track['artists'] as List<dynamic>?) ?? <dynamic>[];
    final subtitle = artists.isNotEmpty
        ? (artists.first as Map<String, dynamic>)['name'] as String? ?? ''
        : '';
    final durationMs = (track['duration'] as num?)?.toInt() ?? 0;
    final preview = track['audioPreview'] as Map<String, dynamic>? ?? {};
    final previewUrl = preview['url'] as String? ?? '';
    final url = 'https://open.spotify.com/track/$id';

    return SpotifyDetailTrack(
      id: id,
      title: title,
      subtitle: subtitle,
      durationSeconds: (durationMs / 1000).round(),
      previewUrl: previewUrl,
      url: url,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'durationSeconds': durationSeconds,
        'previewUrl': previewUrl,
        'url': url,
      };
}