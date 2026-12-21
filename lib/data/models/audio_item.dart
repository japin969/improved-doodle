/// Item di queue audio yang dikirim ke Kotlin (Media3 ExoPlayer via
/// AudioChannelBridge.setQueue).
class AudioItem {
  final String url;
  final String videoId;
  final String title;
  final String artist;
  final String? thumbnail;
  final int durationMs;

  const AudioItem({
    required this.url,
    required this.videoId,
    required this.title,
    required this.artist,
    this.thumbnail,
    this.durationMs = 0,
  });

  Map<String, dynamic> toMap() => <String, dynamic>{
        'url': url,
        'videoId': videoId,
        'title': title,
        'artist': artist,
        'thumbnail': thumbnail,
        'durationMs': durationMs,
      };
}
