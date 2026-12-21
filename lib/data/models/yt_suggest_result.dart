import 'yt_track.dart';

/// Hasil autocomplete search: text suggestions + entity suggestions (track).
class YtSuggestResult {
  final String input;
  final List<String> suggestions; // text suggestions
  final List<YtTrack> entities; // entity suggestions

  const YtSuggestResult({
    required this.input,
    this.suggestions = const <String>[],
    this.entities = const <YtTrack>[],
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'input': input,
        'suggestions': suggestions,
        'entities': entities.map((YtTrack entity) => entity.toJson()).toList(),
      };
}
