import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/deezer_track.dart';
import 'package:jaylircy/data/models/yt_track.dart';
import 'package:jaylircy/data/repositories/fuzzy_match.dart';

import '../fixtures/search_repository_fixtures.dart';

void main() {
  group('FuzzyMatch.normalize', () {
    test('removes brackets/parentheses/punctuation and collapses spaces', () {
      expect(FuzzyMatch.normalize('Hati-Hati (Official Video)'), 'hati hati');
      expect(
        FuzzyMatch.normalize('  TULUS  feat. Somebody '),
        'tulus feat somebody',
      );
      expect(FuzzyMatch.normalize('Track [Remix]'), 'track');
      expect(FuzzyMatch.normalize('A.B.C.'), 'a b c');
      expect(FuzzyMatch.normalize(''), '');
    });
  });

  group('FuzzyMatch.similarity', () {
    test('compares strings with Levenshtein', () {
      expect(FuzzyMatch.similarity('hati hati', 'hati hati'), 1.0);
      expect(FuzzyMatch.similarity('hati hati', 'hati hti'), greaterThan(0.85));
      expect(FuzzyMatch.similarity('hati hati', 'yellow'), lessThan(0.4));
      expect(FuzzyMatch.similarity('', 'x'), 0.0);
      expect(FuzzyMatch.similarity('x', ''), 0.0);
    });
  });

  group('FuzzyMatch.artistScore', () {
    test('scores contains and similarity', () {
      expect(FuzzyMatch.artistScore('tulus', 'tulus'), 1.0);
      expect(FuzzyMatch.artistScore('tulus', 'tulus monokrom'), 1.0);
      expect(FuzzyMatch.artistScore('tulus', 'tulu'), greaterThan(0.7));
      expect(FuzzyMatch.artistScore('tulus', 'coldplay'), lessThan(0.3));
    });
  });

  group('FuzzyMatch.findBestDeezerMatch', () {
    test('matches exact title+artist', () {
      final yt = ytTrackBuilder(
        videoId: 'V1',
        title: 'Hati-Hati',
        subtitle: 'Tulus',
        artists: const <YtArtistRef>[YtArtistRef(name: 'Tulus')],
      );
      final deezer = deezerTrackBuilder(
        id: 'sp_1',
        title: 'Hati-Hati',
        artist: 'Tulus',
      );

      final match = FuzzyMatch.findBestDeezerMatch(yt, [deezer]);

      expect(match, isNotNull);
      expect(match!.id, 'sp_1');
    });

    test('returns null when artist differs', () {
      final yt = ytTrackBuilder(
        title: 'Hati-Hati',
        subtitle: 'Tulus',
        artists: const <YtArtistRef>[YtArtistRef(name: 'Tulus')],
      );
      final deezer = deezerTrackBuilder(
        id: 'sp_1',
        title: 'Hati-Hati',
        artist: 'Other Artist',
      );

      expect(FuzzyMatch.findBestDeezerMatch(yt, [deezer]), isNull);
    });

    test('returns null when title differs', () {
      final yt = ytTrackBuilder(
        title: 'Hati-Hati',
        subtitle: 'Tulus',
        artists: const <YtArtistRef>[YtArtistRef(name: 'Tulus')],
      );
      final deezer = deezerTrackBuilder(
        id: 'sp_1',
        title: 'Another Song',
        artist: 'Tulus',
      );

      expect(FuzzyMatch.findBestDeezerMatch(yt, [deezer]), isNull);
    });

    test('returns null for empty candidates or empty title', () {
      final yt = ytTrackBuilder(
        title: 'Hati-Hati',
        subtitle: 'Tulus',
        artists: const <YtArtistRef>[YtArtistRef(name: 'Tulus')],
      );
      final deezer = deezerTrackBuilder(
        id: 'sp_1',
        title: 'Hati-Hati',
        artist: 'Tulus',
      );
      final emptyTitle = ytTrackBuilder(
        title: '',
        subtitle: 'Tulus',
        artists: const <YtArtistRef>[YtArtistRef(name: 'Tulus')],
      );

      expect(FuzzyMatch.findBestDeezerMatch(yt, const <DeezerTrack>[]), isNull);
      expect(FuzzyMatch.findBestDeezerMatch(emptyTitle, [deezer]), isNull);
    });

    test('picks highest score among multiple candidates', () {
      final yt = ytTrackBuilder(
        title: 'Hati-Hati',
        subtitle: 'Tulus',
        artists: const <YtArtistRef>[YtArtistRef(name: 'Tulus')],
      );
      final exact = deezerTrackBuilder(
        id: 'sp_exact',
        title: 'Hati-Hati',
        artist: 'Tulus',
      );
      final loose = deezerTrackBuilder(
        id: 'sp_loose',
        title: 'HatiHati',
        artist: 'Tulus',
      );

      final match = FuzzyMatch.findBestDeezerMatch(yt, [loose, exact]);

      expect(match, isNotNull);
      expect(match!.id, 'sp_exact');
    });
  });
}
