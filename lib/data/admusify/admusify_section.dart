import 'admusify_search_result.dart';

/// Model section ADMUSIFY (dari /api/section).
class AdmusifySection {
  final String key;
  final String label;
  final List<AdmusifySong> songs;

  const AdmusifySection({
    required this.key,
    required this.label,
    required this.songs,
  });

  factory AdmusifySection.fromJson(Map<String, dynamic> json) {
    return AdmusifySection(
      key: json['key'] as String? ?? '',
      label: json['label'] as String? ?? '',
      songs: (json['songs'] as List<dynamic>? ?? <dynamic>[])
          .map((e) => AdmusifySong.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}