import 'unified_search_shelf.dart';
import 'unified_track.dart';
import 'yt_top_result.dart';

/// Hasil search terpadu (YTMusic primary + Deezer enrichment).
class UnifiedSearchPage {
  final String query;
  final String filter;
  final YtTopResult? topResult;
  final List<UnifiedSearchShelf> shelves;
  final List<UnifiedTrack> items;
  final String? nextContinuation;
  final int totalResults;
  final int enrichedCount; // jumlah track yang dapat Deezer match
  final int deezerCandidateCount; // jumlah kandidat dari Deezer (untuk debug)

  const UnifiedSearchPage({
    required this.query,
    required this.filter,
    this.topResult,
    this.shelves = const <UnifiedSearchShelf>[],
    this.items = const <UnifiedTrack>[],
    this.nextContinuation,
    this.totalResults = 0,
    this.enrichedCount = 0,
    this.deezerCandidateCount = 0,
  });

  bool get hasMore => nextContinuation != null && nextContinuation!.isNotEmpty;

  int get totalItems => shelves.isNotEmpty
      ? shelves.fold(
          0, (int sum, UnifiedSearchShelf shelf) => sum + shelf.count)
      : items.length;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'query': query,
        'filter': filter,
        'topResultTitle': topResult?.title,
        'shelves':
            shelves.map((UnifiedSearchShelf shelf) => shelf.toJson()).toList(),
        'items': items.map((UnifiedTrack item) => item.toJson()).toList(),
        'nextContinuation': nextContinuation,
        'totalResults': totalResults,
        'enrichedCount': enrichedCount,
        'deezerCandidateCount': deezerCandidateCount,
      };
}
