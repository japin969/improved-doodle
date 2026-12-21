import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/yt_search_page.dart';
import 'package:jaylircy/data/models/yt_search_shelf.dart';
import 'package:jaylircy/data/models/yt_top_result.dart';
import 'package:jaylircy/data/models/yt_track.dart';
import 'package:jaylircy/data/repositories/search_repository.dart';
import 'package:jaylircy/data/spotify_meta/spotify_meta_exception.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_client.dart';

import '../fixtures/search_repository_fixtures.dart';
import '../helpers/fake_apis.dart';

void main() {
  group('SearchRepository.search', () {
    test('enriches matching tracks and counts', () async {
      final ytApi = FakeYtMusicApi(sampleYtPage);
      final spotify = FakeSpotifyMetaApi()..response = sampleDeezerTracks;
      final repo = SearchRepository(ytMusic: ytApi, spotifyMeta: spotify);

      final page = await repo.search('Tulus');

      expect(page.shelves, hasLength(1));
      expect(page.shelves.single.category, 'Lagu');
      expect(page.shelves.single.items, hasLength(3));
      expect(page.shelves.single.items[0].enriched, isTrue);
      expect(
        page.shelves.single.items[0].thumbnail,
        sampleDeezerTracks[0].thumbnail,
      );
      expect(page.shelves.single.items[1].enriched, isTrue);
      expect(
        page.shelves.single.items[1].thumbnail,
        sampleDeezerTracks[1].thumbnail,
      );
      expect(page.shelves.single.items[2].enriched, isFalse);
      expect(page.enrichedCount, 2);
      expect(page.deezerCandidateCount, 3);
      expect(ytApi.calls, hasLength(1));
      expect(ytApi.calls.single['query'], 'Tulus');
      expect(ytApi.calls.single['filter'], 'all');
      expect(spotify.calls, hasLength(1));
      expect(spotify.calls.single, 'Tulus');
    });

    test('keeps un-enriched results when Deezer fails', () async {
      final ytApi = FakeYtMusicApi(sampleYtPage);
      final spotify = FakeSpotifyMetaApi()
        ..shouldThrow = true
        ..throwWith = const SpotifyMetaException('boom', type: 'network');
      final repo = SearchRepository(ytMusic: ytApi, spotifyMeta: spotify);

      final page = await repo.search('Tulus');

      expect(page.shelves.single.items, hasLength(3));
      expect(page.shelves.single.items.every((t) => !t.enriched), isTrue);
      expect(page.enrichedCount, 0);
      expect(page.deezerCandidateCount, 0);
      expect(ytApi.calls, hasLength(1));
      expect(spotify.calls, hasLength(1));
    });

    test('propagates YTMusic failure', () async {
      final ytApi = FakeYtMusicApi(sampleYtPage)
        ..shouldThrow = true
        ..throwWith = YtMusicException(message: 'boom', type: 'network');
      final repo = SearchRepository(
        ytMusic: ytApi,
        spotifyMeta: FakeSpotifyMetaApi(),
      );

      await expectLater(
        repo.search('Tulus'),
        throwsA(isA<YtMusicException>()),
      );
    });

    test('continuation skips Deezer and enrichment', () async {
      final ytApi = FakeYtMusicApi(sampleYtPage);
      final spotify = FakeSpotifyMetaApi()..response = sampleDeezerTracks;
      final repo = SearchRepository(ytMusic: ytApi, spotifyMeta: spotify);

      final page = await repo.search('Tulus', continuation: 'CONT_1');

      expect(ytApi.calls.single['continuation'], 'CONT_1');
      expect(ytApi.calls.single['query'], 'Tulus');
      expect(spotify.calls, isEmpty);
      expect(page.shelves.single.items.every((t) => !t.enriched), isTrue);
      expect(page.enrichedCount, 0);
    });

    test('enrich false skips Deezer', () async {
      final ytApi = FakeYtMusicApi(sampleYtPage);
      final spotify = FakeSpotifyMetaApi()..response = sampleDeezerTracks;
      final repo = SearchRepository(ytMusic: ytApi, spotifyMeta: spotify);

      final page = await repo.search('Tulus', enrich: false);

      expect(ytApi.calls, hasLength(1));
      expect(spotify.calls, isEmpty);
      expect(page.shelves.single.items.every((t) => !t.enriched), isTrue);
      expect(page.enrichedCount, 0);
    });

    test('dedups by videoId per shelf and keeps null videoId', () async {
      final dedupPage = YtSearchPage(
        query: 'x',
        filter: 'all',
        shelves: [
          YtSearchShelf(
            category: 'Lagu',
            items: [
              ytTrackBuilder(videoId: 'V1', title: 'Same', subtitle: 'Artist'),
              ytTrackBuilder(videoId: 'V2', title: 'Two', subtitle: 'Artist'),
              ytTrackBuilder(
                videoId: 'V1',
                title: 'Same Again',
                subtitle: 'Artist',
              ),
              ytTrackBuilder(
                videoId: null,
                browseId: 'MPREb_1',
                title: 'No Video',
                subtitle: 'Artist',
              ),
            ],
          ),
        ],
        items: const <YtTrack>[],
      );
      final repo = SearchRepository(
        ytMusic: FakeYtMusicApi(dedupPage),
        spotifyMeta: FakeSpotifyMetaApi(),
      );

      final page = await repo.search('x');

      expect(page.shelves.single.items, hasLength(3));
      expect(page.shelves.single.items[0].videoId, 'V1');
      expect(page.shelves.single.items[0].title, 'Same');
      expect(page.shelves.single.items[2].videoId, isNull);
      expect(page.shelves.single.items[2].browseId, 'MPREb_1');
    });

    test('preserves topResult from YTMusic', () async {
      final repo = SearchRepository(
        ytMusic: FakeYtMusicApi(sampleYtPage),
        spotifyMeta: FakeSpotifyMetaApi()..response = sampleDeezerTracks,
      );

      final page = await repo.search('Tulus');

      expect(page.topResult, isNotNull);
      expect(page.topResult!.title, 'Tulus');
      expect(page.topResult, isA<YtTopResult>());
    });

    test('handles multiple shelves including album without videoId', () async {
      final multiPage = YtSearchPage(
        query: 'x',
        filter: 'all',
        shelves: [
          YtSearchShelf(
            category: 'Lagu',
            items: [
              ytTrackBuilder(videoId: 'V1', title: 'One', subtitle: 'Artist'),
              ytTrackBuilder(videoId: 'V2', title: 'Two', subtitle: 'Artist'),
              ytTrackBuilder(videoId: 'V3', title: 'Three', subtitle: 'Artist'),
            ],
          ),
          YtSearchShelf(
            category: 'Album',
            items: [
              ytTrackBuilder(
                videoId: null,
                browseId: 'MPREb_1',
                title: 'Album One',
                subtitle: 'Artist',
              ),
              ytTrackBuilder(
                videoId: null,
                browseId: 'MPREb_2',
                title: 'Album Two',
                subtitle: 'Artist',
              ),
            ],
          ),
        ],
        items: const <YtTrack>[],
      );
      final repo = SearchRepository(
        ytMusic: FakeYtMusicApi(multiPage),
        spotifyMeta: FakeSpotifyMetaApi(),
      );

      final page = await repo.search('x');

      expect(page.shelves, hasLength(2));
      expect(page.shelves[0].category, 'Lagu');
      expect(page.shelves[0].items, hasLength(3));
      expect(page.shelves[1].category, 'Album');
      expect(page.shelves[1].items, hasLength(2));
      expect(
        page.shelves[1].items.every(
          (t) => t.browseId != null && t.videoId == null && !t.enriched,
        ),
        isTrue,
      );
    });
  });
}
