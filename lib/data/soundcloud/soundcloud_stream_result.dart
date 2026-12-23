/// Hasil stream HLS SoundCloud.
class SoundcloudStreamResult {
  final String streamUrl; // m3u8 URL
  final String preset;
  final String protocol;
  final String title;
  final String artist;
  final int durationSeconds;
  final String trackUrl; // permalink_url

  const SoundcloudStreamResult({
    required this.streamUrl,
    required this.preset,
    required this.protocol,
    required this.title,
    required this.artist,
    required this.durationSeconds,
    required this.trackUrl,
  });

  factory SoundcloudStreamResult.fromJson(
    Map<String, dynamic> json, {
    required String title,
    required String artist,
    required int durationSeconds,
    required String trackUrl,
  }) {
    return SoundcloudStreamResult(
      streamUrl: json['url'] as String? ?? '',
      preset: json['preset'] as String? ?? '',
      protocol: json['format']?['protocol'] as String? ?? 'hls',
      title: title,
      artist: artist,
      durationSeconds: durationSeconds,
      trackUrl: trackUrl,
    );
  }
}

/// Transcoding item dari track.media.transcodings.
class SoundcloudTranscoding {
  final String url;
  final String preset;
  final String protocol;
  final String format;

  const SoundcloudTranscoding({
    required this.url,
    required this.preset,
    required this.protocol,
    required this.format,
  });

  factory SoundcloudTranscoding.fromJson(Map<String, dynamic> json) {
    final format = json['format'] as Map<String, dynamic>? ?? {};
    return SoundcloudTranscoding(
      url: json['url'] as String? ?? '',
      preset: format['preset'] as String? ?? '',
      protocol: format['protocol'] as String? ?? '',
      format: format['mime_type'] as String? ?? '',
    );
  }
}