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

void main() {
  late FakePlaybackApi api;
  late List<List<AudioItem>> setQueueCalls;
  int playCount = 0;
  int pauseCount = 0;
  late PlaybackController controller;

  setUp(() {
    api = FakePlaybackApi();
    setQueueCalls = <List<AudioItem>>[];
    playCount = 0;
    pauseCount = 0;
    controller = PlaybackController(
      api: api,
      setQueue: (items, {userAgent}) async => setQueueCalls.add(items),
      play: () async => playCount++,
      pause: () async => pauseCount++,
      audioStream: const Stream<PlaybackState>.empty(),
    );
  });

  test('videoId: playTrack -> setQueue 1 -> play -> state', () async {
    final ok = await controller.playFromTrackOrItem(
      videoId: 'VID1',
      title: 'Song One',
      artist: 'Artist One',
      thumbnail: 'https://example.com/a.jpg',
    );

    expect(ok, isTrue);
    expect(api.playIds, <String>['VID1']);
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
  });

  test('playlistId: resolve album -> first immediate -> preload queue multi',
      () async {
    api.album = const YtAlbumResult(
      browseId: 'PLTEST',
      tracks: <YtTrack>[
        YtTrack(
          videoId: 'P1',
          title: 'Track One',
          subtitle: 'Artist One',
          banner: 'https://example.com/p1.jpg',
        ),
        YtTrack(
          videoId: 'P2',
          title: 'Track Two',
          subtitle: 'Artist Two',
          banner: 'https://example.com/p2.jpg',
        ),
        YtTrack(
          browseId: 'MPREb_album',
          title: 'Album Item',
          subtitle: 'Album',
        ),
      ],
    );

    final ok = await controller.playFromTrackOrItem(
      playlistId: 'PLTEST',
      title: 'My Mix',
      artist: 'Mix Artist',
    );

    expect(ok, isTrue);
    expect(api.playIds, <String>['P1', 'P2']);
    // setQueue pertama [P1], lalu ekstensi [P1, P2] (tanpa item tanpa videoId).
    expect(setQueueCalls, hasLength(2));
    expect(setQueueCalls.first.single.videoId, 'P1');
    expect(
      setQueueCalls.last.map((AudioItem e) => e.videoId).toList(),
      <String>['P1', 'P2'],
    );
    expect(setQueueCalls.last.first.title, 'Track One');
    expect(playCount, 2); // play pertama + play ekstensi queue
    expect(controller.state.currentTitle, 'Track One');
    expect(controller.state.isPlaying, isTrue);
    expect(controller.state.isBuffering, isFalse);
  });

  test('browseId UC -> getArtist Top Songs -> play first', () async {
    api.artist = const YtArtistResult(
      browseId: 'UC123',
      name: 'Artist',
      sections: <YtSection>[
        YtSection(
          title: 'Discography',
          items: <YtTrack>[
            YtTrack(
              videoId: 'X1',
              title: 'Old',
              subtitle: 'Artist',
            ),
          ],
        ),
        YtSection(
          title: 'Top Songs',
          items: <YtTrack>[
            YtTrack(
              videoId: 'T1',
              title: 'Hit',
              subtitle: 'Artist',
              banner: 'https://example.com/t1.jpg',
            ),
          ],
        ),
      ],
    );

    final ok = await controller.playFromTrackOrItem(
      browseId: 'UC123',
      title: 'Artist',
    );

    expect(ok, isTrue);
    expect(api.playIds, <String>['T1']);
    expect(setQueueCalls.single.single.videoId, 'T1');
    expect(setQueueCalls.single.single.title, 'Hit');
  });

  test('resolve gagal -> false + error, tanpa setQueue/play', () async {
    api.album = const YtAlbumResult(
      browseId: 'PLEMPTY',
      tracks: <YtTrack>[],
    );

    final ok = await controller.playFromTrackOrItem(
      browseId: 'PLEMPTY',
      title: 'Empty Mix',
      artist: 'Artist',
    );

    expect(ok, isFalse);
    expect(setQueueCalls, isEmpty);
    expect(playCount, 0);
    expect(controller.state.error,
        contains('Gagal memuat lagu dari mix/playlist ini'));
    expect(controller.state.isResolving, isFalse);
    expect(controller.state.isBuffering, isFalse);
  });

  test('videoId stream tidak tersedia -> false + error', () async {
    api.playResult = const YtPlayResult(videoId: 'VIDX');

    final ok = await controller.playFromTrackOrItem(
      videoId: 'VIDX',
      title: 'No Stream',
    );

    expect(ok, isFalse);
    expect(setQueueCalls, isEmpty);
    expect(playCount, 0);
    expect(
      controller.state.error,
      contains('Gagal memutar lagu (stream tidak tersedia)'),
    );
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
