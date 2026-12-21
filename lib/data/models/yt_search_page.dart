import 'yt_search_shelf.dart';
import 'yt_top_result.dart';
import 'yt_track.dart';

/// Hasil satu halaman search YouTube Music + continuation untuk infinite scroll.
class YtSearchPage {
  final String query;
  final String
      filter; // 'all' | 'songs' | 'videos' | 'albums' | 'artists' | 'playlists'
  final YtTopResult? topResult;
  final List<YtSearchShelf> shelves; // kalau ada musicShelfRenderer
  final List<YtTrack> items; // kalau tidak ada shelves (hasil datar)
  final String? nextContinuation;
  final int totalResults;

  const YtSearchPage({
    required this.query,
    required this.filter,
    this.topResult,
    this.shelves = const <YtSearchShelf>[],
    this.items = const <YtTrack>[],
    this.nextContinuation,
    this.totalResults = 0,
  });

  bool get hasMore => nextContinuation != null && nextContinuation!.isNotEmpty;

  int get totalItems => shelves.isNotEmpty
      ? shelves.fold(0, (int sum, YtSearchShelf shelf) => sum + shelf.count)
      : items.length;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'query': query,
        'filter': filter,
        'topResult': topResult?.toJson(),
        'shelves':
            shelves.map((YtSearchShelf shelf) => shelf.toJson()).toList(),
        'items': items.map((YtTrack item) => item.toJson()).toList(),
        'nextContinuation': nextContinuation,
        'totalResults': totalResults,
        'totalItems': totalItems,
      };
}
