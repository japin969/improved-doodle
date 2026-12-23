import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/audio_item.dart';
import 'package:jaylircy/data/models/playback_state.dart';
import 'package:jaylircy/data/models/yt_album_result.dart';
import 'package:jaylircy/data/models/yt_artist_result.dart';
import 'package:jaylircy/data/models/yt_play_result.dart';
import 'package:jaylircy/data/models/yt_search_page.dart';
import 'package:jaylircy/data/models/yt_section.dart';
import 'package:jaylircy/data/models/yt_track.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';
import 'package:jaylircy/data/ytmusic/youtube_explode_scraper.dart';
import 'package:jaylircy/services/playback_controller.dart';
import 'package:jaylircy/services/multi_source_playback_resolver.dart';

import 'helpers/fake_apis.dart';

class FakePlaybackApi extends YtMusicApi {
  FakePlaybackApi() : super(client: NoopYtMusicClient());

  YtPlayResult? playResult;
  YtAlbumResult? album;
  YtArtistResult? artist;
  YtSearchPage? searchResult;
  final List<String> playIds = <String>[];

  @override
  Future<YtPlayResult> playTrack(
    String videoId, {
    YoutubeExplodeScraper? scraper,
  }) async {
    playIds.add(videoId);
    final result = playResult;
    if (result != null) return result;
    return YtPlayResult(
      videoId: videoId,
      streamUrl: 'https://example.com/$videoId',
    );
  }

  @override
  Future<YtAlbumResult> getPlaylistOrAlbum(
    String browseId, {
    String? continuation,
  }) async =>
      album ?? YtAlbumResult(browseId: browseId, tracks: const <YtTrack>[]);

  @override
  Future<YtArtistResult> getArtist(String browseId) async =>
      artist ??
      YtArtistResult(browseId: browseId, sections: const <YtSection>[]);

  @override
  Future<YtSearchPage> searchPage(
    String query, {
    String filter = 'all',
    String? continuation,
  }) async =>
      searchResult ?? YtSearchPage(query: query, filter: filter);
}

class FakeResolver extends MultiSourcePlaybackResolver {
  FakeResolver({YtMusicApi? api}) : super(ytMusicApi: api);

  ResolvedPlayback? resolvedResult;
  PlaybackException? resolvedError;

  @override
  Future<ResolvedPlayback> resolveFromTrack(YtTrack track) async {
    if (resolvedError != null) throw resolvedError!;
    if (resolvedResult != null) return resolvedResult!;
    return ResolvedPlayback(
      items: [AudioItem(
        url: 'https://example.com/${track.videoId ?? track.sourceId}',
        videoId: track.videoId ?? track.sourceId ?? 'test',
        title: track.title,
        artist: track.subtitle,
        thumbnail: track.banner,
      )],
      source: 'test',
      currentTitle: track.title,
      currentArtist: track.subtitle,
      thumbnail: track.banner,
    );
  }
}

void main() {
  late FakePlaybackApi api;
  late FakeResolver resolver;
  late List<List<AudioItem>> setQueueCalls;
  int playCount = 0;
  int pauseCount = 0;
  late PlaybackController controller;

  setUp(() {
    api = FakePlaybackApi();
    resolver = FakeResolver(api: api);
    setQueueCalls = <List<AudioItem>>[];
    playCount = 0;
    pauseCount = 0;
    controller = PlaybackController(
      resolver: resolver,
      setQueue: (items, {userAgent}) async => setQueueCalls.add(items),
      play: () async => playCount++,
      pause: () async => pauseCount++,
      audioStream: const Stream<PlaybackState>.empty(),
    );
  });

  test('videoId: playYtTrack -> setQueue 1 -> play -> state', () async {
    final ok = await controller.playYtTrack(const YtTrack(
      videoId: 'VID1',
      title: 'Song One',
      subtitle: 'Artist One',
      banner: 'https://example.com/a.jpg',
      source: 'ytmusic',
      sourceId: 'VID1',
    ));

    expect(ok, isTrue);
    expect(setQueueCalls, hasLength(1));
    expect(setQueueCalls.single, hasLength(1));
    expect(setQueueCalls.single.single.url, 'https://example.com/VID1');
    expect(setQueueCalls.single.single.title, 'Song One');
    expect(setQueueCalls.single.single.artist, 'Artist One');
    expect(playCount, 1);
    expect(controller.state.isPlaying, isTrue);
    expect(controller.state.isBuffering, isFalse);
    expect(controller.state.isResolving, isFalse);
    expect(controller.state.currentTitle, 'Song One');
    expect(controller.state.currentArtist, 'Artist One');
    expect(controller.state.currentSource, 'test');
  });

  test('admusify source: resolves via resolver', () async {
    final ok = await controller.playYtTrack(const YtTrack(
      source: 'admusify',
      sourceId: 'adm_123',
      title: 'ADM Song',
      subtitle: 'ADM Artist',
      banner: 'https://example.com/adm.jpg',
    ));

    expect(ok, isTrue);
    expect(setQueueCalls, hasLength(1));
    expect(setQueueCalls.single.single.title, 'ADM Song');
  });

  test('soundcloud source: resolves via resolver', () async {
    final ok = await controller.playYtTrack(const YtTrack(
      source: 'soundcloud',
      sourceId: 'sc_456',
      sourceUrl: 'https://soundcloud.com/user/track',
      title: 'SC Song',
      subtitle: 'SC Artist',
      banner: 'https://example.com/sc.jpg',
    ));

    expect(ok, isTrue);
    expect(setQueueCalls, hasLength(1));
    expect(setQueueCalls.single.single.title, 'SC Song');
  });

  test('resolver error -> false + error', () async {
    resolver.resolvedError = const PlaybackException('Resolver failed');

    final ok = await controller.playYtTrack(const YtTrack(
      videoId: 'VIDX',
      title: 'Error Track',
    ));

    expect(ok, isFalse);
    expect(setQueueCalls, isEmpty);
    expect(playCount, 0);
    expect(controller.state.error, contains('Resolver failed'));
    expect(controller.state.isResolving, isFalse);
    expect(controller.state.isBuffering, isFalse);
  });

  test('togglePlayback memanggil play/pause native', () async {
    await controller.togglePlayback(); // isPlaying false -> play
    expect(playCount, 1);
    expect(controller.state.isPlaying, isTrue);

    await controller.togglePlayback(); // isPlaying true -> pause
    expect(pauseCount, 1);
    expect(controller.state.isPlaying, isFalse);
  });
}