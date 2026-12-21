import '../models/deezer_track.dart';
import '../models/yt_track.dart';

/// Fuzzy matching YTMusic track ↔ Deezer candidate (pure function).
class FuzzyMatch {
  /// Normalisasi: lowercase, hapus kurung/siku, hapus tanda baca,
  /// collapse whitespace.
  static String normalize(String input) {
    var s = input.toLowerCase().trim();
    s = s.replaceAll(RegExp(r'\([^)]*\)'), ' '); // hapus dalam kurung
    s = s.replaceAll(RegExp(r'\[[^\]]*\]'), ' '); // hapus dalam siku
    s = s.replaceAll(RegExp(r'[^\w\s]'), ' '); // hapus tanda baca
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    return s;
  }

  /// Levenshtein-based similarity. Return 0.0..1.0.
  static double similarity(String a, String b) {
    if (a == b) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;
    final distance = _levenshtein(a, b);
    final maxLen = a.length > b.length ? a.length : b.length;
    return 1.0 - (distance / maxLen);
  }

  /// Skor match artist: contains → 1.0, selain itu similarity.
  static double artistScore(String a, String b) {
    if (a.isEmpty || b.isEmpty) return 0.0;
    if (a.contains(b) || b.contains(a)) return 1.0;
    return similarity(a, b);
  }

  /// Cari best match Deezer untuk sebuah YTMusic track.
  /// Return null kalau tidak ada yang lolos threshold.
  static DeezerTrack? findBestDeezerMatch(
    YtTrack yt,
    List<DeezerTrack> candidates,
  ) {
    if (candidates.isEmpty) return null;
    final ytTitle = normalize(yt.title);
    final ytArtistRaw = yt.artists.isNotEmpty
        ? yt.artists.map((YtArtistRef artist) => artist.name).join(' ')
        : yt.subtitle;
    final ytArtist = normalize(ytArtistRaw);

    if (ytTitle.isEmpty) return null;

    DeezerTrack? best;
    double bestScore = 0;

    for (final d in candidates) {
      final dTitle = normalize(d.title);
      final dArtist = normalize(d.artist);

      final titleSim = similarity(ytTitle, dTitle);
      if (titleSim < 0.8) continue; // threshold judul

      final artistSim = artistScore(ytArtist, dArtist);
      if (artistSim < 0.7) continue; // threshold artist

      final score = titleSim * 0.6 + artistSim * 0.4;
      if (score > bestScore) {
        bestScore = score;
        best = d;
      }
    }

    return best;
  }

  static int _levenshtein(String a, String b) {
    final m = a.length;
    final n = b.length;
    if (m == 0) return n;
    if (n == 0) return m;

    var prev = List<int>.generate(n + 1, (i) => i);
    var curr = List<int>.filled(n + 1, 0);

    for (var i = 1; i <= m; i++) {
      curr[0] = i;
      for (var j = 1; j <= n; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        final deletion = prev[j] + 1;
        final insertion = curr[j - 1] + 1;
        final substitution = prev[j - 1] + cost;
        curr[j] = deletion < insertion
            ? (deletion < substitution ? deletion : substitution)
            : (insertion < substitution ? insertion : substitution);
      }
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }
    return prev[n];
  }
}
