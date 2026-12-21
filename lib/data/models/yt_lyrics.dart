/// Satu baris lirik (synced) dengan timestamp milidetik.
class YtLyricsLine {
  final String text;
  final int startMs;
  final int endMs;

  const YtLyricsLine({
    required this.text,
    required this.startMs,
    required this.endMs,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'text': text,
        'startMs': startMs,
        'endMs': endMs,
      };
}

/// Lirik hasil player/next (description atau timed lyrics).
class YtLyrics {
  final String? browseId;
  final bool synced;
  final String text;
  final List<YtLyricsLine> lines;
  final String? source;

  const YtLyrics({
    this.browseId,
    required this.synced,
    required this.text,
    this.lines = const <YtLyricsLine>[],
    this.source,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'browseId': browseId,
        'synced': synced,
        'text': text,
        'lines': lines.map((YtLyricsLine line) => line.toJson()).toList(),
        'source': source,
      };
}
