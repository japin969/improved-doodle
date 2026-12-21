/// Format audio (adaptiveFormats) dari response player YouTube Music.
class YtAudioFormat {
  final int? itag;
  final String mimeType;
  final int? bitrate;
  final String? audioQuality;
  final int? contentLength;
  final String url;

  const YtAudioFormat({
    this.itag,
    required this.mimeType,
    this.bitrate,
    this.audioQuality,
    this.contentLength,
    required this.url,
  });

  bool get isM4a => mimeType.toLowerCase().startsWith('audio/mp4');
  bool get isWebm => mimeType.toLowerCase().startsWith('audio/webm');

  Map<String, dynamic> toJson() => <String, dynamic>{
        'itag': itag,
        'mimeType': mimeType,
        'bitrate': bitrate,
        'audioQuality': audioQuality,
        'contentLength': contentLength,
        'url': url,
      };
}
