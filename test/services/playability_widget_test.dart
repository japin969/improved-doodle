import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/audio_item.dart';
import 'package:jaylircy/data/models/playback_state.dart';
import 'package:jaylircy/data/models/yt_play_result.dart';
import 'package:jaylircy/data/models/yt_track.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_client.dart';
import 'package:jaylircy/data/ytmusic/youtube_explode_scraper.dart';
import 'package:jaylircy/features/home/widgets/track_card_horizontal.dart';
import 'package:jaylircy/services/playback_controller.dart';
import 'package:jaylircy/services/multi_source_playback_resolver.dart';

/// Stub resolver yang mengembalikan AudioItem valid (bukan preview).
class StubResolver extends MultiSourcePlaybackResolver {
  StubResolver() : super(ytMusicApi: FakeApi());

  @override
  Future<ResolvedPlayback> resolveFromTrack(YtTrack track) async {
    final id = track.videoId ?? track.sourceId ?? 'x';
    return ResolvedPlayback(
      items: [AudioItem(
        url: 'https://stream.valid/$id',
        videoId: id,
        title: track.title,
        artist: track.subtitle,
        thumbnail: track.banner,
        durationMs: 1000,
      )],
      source: 'ytmusic',
      currentTitle: track.title,
      currentArtist: track.subtitle,
      thumbnail: track.banner,
    );
  }
}

class FakeApi extends YtMusicApi {
  FakeApi() : super(client: NoopClient());

  @override
  Future<YtPlayResult> playTrack(
    String videoId, {
    YoutubeExplodeScraper? scraper,
  }) async =>
      YtPlayResult(videoId: videoId, streamUrl: 'https://stream.valid/$videoId');
}

class NoopClient extends YtMusicClient {
  @override
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    String? userAgent,
    Map<String, String>? extraHeaders,
    Map<String, String>? queryParams,
  }) async =>
      throw StateError('noop');
}

void main() {
  group('Playability: tap kartu Home memanggil PlaybackController + setQueue', () {
    testWidgets('tap TrackCardHorizontal (admusify, sourceId no videoId) -> resolve -> setQueue -> play',
        (tester) async {
      final setQueueCalls = <List<AudioItem>>[];
      var playCount = 0;

      final controller = PlaybackController(
        resolver: StubResolver(),
        setQueue: (items, {userAgent}) async => setQueueCalls.add(items),
        play: () async => playCount++,
        pause: () async {},
        audioStream: const Stream<PlaybackState>.empty(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            playbackControllerProvider.overrideWith((ref) => controller),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: TrackCardHorizontal(
                  track: const YtTrack(
                    source: 'admusify',
                    sourceId: 'adm_123',
                    title: 'Test Song',
                    subtitle: 'Test Artist',
                    banner: 'https://example.com/c.jpg',
                  ),
                  onTap: () => controller.playYtTrack(const YtTrack(
                    source: 'admusify',
                    sourceId: 'adm_123',
                    title: 'Test Song',
                    subtitle: 'Test Artist',
                    banner: 'https://example.com/c.jpg',
                  )),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final card = find.byType(TrackCardHorizontal);
      expect(card, findsOneWidget);

      await tester.tap(card);
      await tester.pumpAndSettle();

      expect(setQueueCalls, hasLength(1));
      expect(setQueueCalls.single.single.url, 'https://stream.valid/adm_123');
      expect(playCount, 1);
      expect(controller.state.currentTitle, 'Test Song');
      expect(controller.state.isPlaying, isTrue);
    });

    testWidgets('tap kartu YTMusic (videoId) -> resolve -> setQueue -> play',
        (tester) async {
      final setQueueCalls = <List<AudioItem>>[];
      var playCount = 0;

      final controller = PlaybackController(
        resolver: StubResolver(),
        setQueue: (items, {userAgent}) async => setQueueCalls.add(items),
        play: () async => playCount++,
        pause: () async {},
        audioStream: const Stream<PlaybackState>.empty(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            playbackControllerProvider.overrideWith((ref) => controller),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: TrackCardHorizontal(
                  track: const YtTrack(
                    videoId: 'VID1',
                    title: 'YT Song',
                    subtitle: 'YT Artist',
                    banner: 'https://example.com/y.jpg',
                  ),
                  onTap: () => controller.playYtTrack(const YtTrack(
                    videoId: 'VID1',
                    title: 'YT Song',
                    subtitle: 'YT Artist',
                    banner: 'https://example.com/y.jpg',
                  )),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TrackCardHorizontal));
      await tester.pumpAndSettle();

      expect(setQueueCalls, hasLength(1));
      expect(setQueueCalls.single.single.url, 'https://stream.valid/VID1');
      expect(playCount, 1);
    });

    testWidgets('resolver all-fail -> controller state.error, isPlaying false',
        (tester) async {
      final failingController = PlaybackController(
        resolver: _FailingResolver(),
        setQueue: (items, {userAgent}) async {},
        play: () async {},
        pause: () async {},
        audioStream: const Stream<PlaybackState>.empty(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            playbackControllerProvider.overrideWith((ref) => failingController),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: TrackCardHorizontal(
                  track: const YtTrack(
                    videoId: 'X',
                    title: 'Fail',
                    subtitle: 'Artist',
                  ),
                  onTap: () => failingController.playYtTrack(const YtTrack(
                    videoId: 'X',
                    title: 'Fail',
                    subtitle: 'Artist',
                  )),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TrackCardHorizontal));
      await tester.pumpAndSettle();

      expect(failingController.state.isPlaying, isFalse);
      expect(failingController.state.error, isNotNull);
      expect(failingController.state.error, contains('Semua sumber gagal'));
    });
  });

  testWidgets('PlayableScale/PlayableState guard: preview URL tidak masuk setQueue',
      (tester) async {
    // Resolver menghasilkan stream valid; pastikan AudioItem bukan preview.
    final setQueueUrls = <String>[];
    final controller = PlaybackController(
      resolver: StubResolver(),
      setQueue: (items, {userAgent}) async => setQueueUrls.addAll(items.map((e) => e.url)),
      play: () async {},
      pause: () async {},
      audioStream: const Stream<PlaybackState>.empty(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          playbackControllerProvider.overrideWith((ref) => controller),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: TrackCardHorizontal(
                track: const YtTrack(
                  source: 'admusify',
                  sourceId: 'adm_1',
                  title: 'Song',
                  subtitle: 'Artist',
                  previewUrl: 'https://preview.example.com/30sec.mp3',
                  banner: 'https://example.com/c.jpg',
                ),
                onTap: () => controller.playYtTrack(const YtTrack(
                  source: 'admusify',
                  sourceId: 'adm_1',
                  title: 'Song',
                  subtitle: 'Artist',
                  previewUrl: 'https://preview.example.com/30sec.mp3',
                  banner: 'https://example.com/c.jpg',
                )),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TrackCardHorizontal));
    await tester.pumpAndSettle();

    expect(setQueueUrls, contains('https://stream.valid/adm_1'));
    expect(setQueueUrls, isNot(contains('https://preview.example.com/30sec.mp3')));
  });
}

class _FailingResolver extends MultiSourcePlaybackResolver {
  _FailingResolver() : super(ytMusicApi: FakeApi());

  @override
  Future<ResolvedPlayback> resolveFromTrack(YtTrack track) async {
    throw const PlaybackException('Semua sumber gagal memutar lagu ini');
  }
}