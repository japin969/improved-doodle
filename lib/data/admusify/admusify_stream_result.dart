/// Hasil stream ADMUSIFY dari /api/stream.
class AdmusifyStreamResult {
  final bool full;
  final List<String> urls;
  final int? duration;
  final String? source;
  final String? resolvedTitle;
  final String? resolvedArtist;
  final String? audio; // urls[0] jika ada

  const AdmusifyStreamResult({
    required this.full,
    required this.urls,
    this.duration,
    this.source,
    this.resolvedTitle,
    this.resolvedArtist,
    this.audio,
  });

  factory AdmusifyStreamResult.fromJson(Map<String, dynamic> json) {
    final urls = (json['urls'] as List<dynamic>? ?? <dynamic>[])
        .map((e) => e as String)
        .toList();
    return AdmusifyStreamResult(
      full: json['full'] as bool? ?? false,
      urls: urls,
      duration: json['duration'] as int?,
      source: json['source'] as String?,
      resolvedTitle: json['resolvedTitle'] as String?,
      resolvedArtist: json['resolvedArtist'] as String?,
      audio: json['audio'] as String?,
    );
  }

  /// Validasi apakah stream bisa diputar (full track, bukan preview).
  bool get isPlayable => full && urls.isNotEmpty && (audio?.isNotEmpty ?? false);
}