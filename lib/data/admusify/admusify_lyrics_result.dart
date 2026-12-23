/// Baris lirik ADMUSIFY.
class AdmusifyLyricsLine {
  final int t; // waktu dalam detik
  final String text;

  const AdmusifyLyricsLine({required this.t, required this.text});

  factory AdmusifyLyricsLine.fromJson(Map<String, dynamic> json) {
    return AdmusifyLyricsLine(
      t: json['t'] as int? ?? 0,
      text: json['text'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        't': t,
        'text': text,
      };
}

/// Hasil lirik ADMUSIFY dari /api/lyrics.
class AdmusifyLyricsResult {
  final bool found;
  final bool synced;
  final List<AdmusifyLyricsLine> lines;
  final String? text; // plain text jika tidak synced

  const AdmusifyLyricsResult({
    required this.found,
    required this.synced,
    required this.lines,
    this.text,
  });

  factory AdmusifyLyricsResult.fromJson(Map<String, dynamic> json) {
    return AdmusifyLyricsResult(
      found: json['found'] as bool? ?? false,
      synced: json['synced'] as bool? ?? false,
      lines: (json['lines'] as List<dynamic>? ?? <dynamic>[])
          .map((e) => AdmusifyLyricsLine.fromJson(e as Map<String, dynamic>))
          .toList(),
      text: json['text'] as String?,
    );
  }
}