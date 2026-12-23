import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/soundcloud/soundcloud_track.dart';
import 'package:jaylircy/data/soundcloud/soundcloud_stream_result.dart';

void main() {
  group('Soundcloud models', () {
    test('SoundcloudTrack fromJson', () {
      final json = <String, dynamic>{
        'id': 123456,
        'title': 'Test Track',
        'user': {'username': 'testuser', 'avatar_url': 'https://example.com/avatar.jpg'},
        'duration': 240000,
        'genre': 'Electronic',
        'playback_count': 10000,
        'likes_count': 500,
        'artwork_url': 'https://example.com/art-large.jpg',
        'permalink_url': 'https://soundcloud.com/testuser/test-track',
      };
      final track = SoundcloudTrack.fromJson(json);
      expect(track.id, 123456);
      expect(track.title, 'Test Track');
      expect(track.username, 'testuser');
      expect(track.durationMs, 240000);
      expect(track.durationSeconds, 240);
      expect(track.genre, 'Electronic');
      expect(track.playbackCount, 10000);
      expect(track.likesCount, 500);
      expect(track.artworkUrl, 'https://example.com/art-large.jpg');
      expect(track.hdArtworkUrl, 'https://example.com/art-t500x500.jpg');
      expect(track.permalinkUrl, 'https://soundcloud.com/testuser/test-track');
    });

    test('SoundcloudTrack hdArtworkUrl fallback to avatar', () {
      final json = <String, dynamic>{
        'id': 123,
        'title': 'No Artwork',
        'user': {'username': 'user', 'avatar_url': 'https://example.com/avatar.jpg'},
        'duration': 180000,
        'permalink_url': 'https://soundcloud.com/user/no-artwork',
      };
      final track = SoundcloudTrack.fromJson(json);
      expect(track.artworkUrl, isNull);
      expect(track.hdArtworkUrl, 'https://example.com/avatar.jpg');
    });

    test('SoundcloudTrack hdArtworkUrl converts -large to -t500x500', () {
      final json = <String, dynamic>{
        'id': 123,
        'title': 'Large Art',
        'user': {'username': 'user'},
        'duration': 180000,
        'artwork_url': 'https://example.com/cover-large.jpg',
        'permalink_url': 'https://soundcloud.com/user/large',
      };
      final track = SoundcloudTrack.fromJson(json);
      expect(track.hdArtworkUrl, 'https://example.com/cover-t500x500.jpg');
    });

    test('SoundcloudSearchResult fromJson', () {
      final json = <String, dynamic>{
        'collection': [
          {'id': 1, 'title': 'Track 1', 'user': {'username': 'u1'}, 'duration': 200000, 'permalink_url': 'url1'},
          {'id': 2, 'title': 'Track 2', 'user': {'username': 'u2'}, 'duration': 180000, 'permalink_url': 'url2'},
        ],
      };
      final result = SoundcloudSearchResult.fromJson(json);
      expect(result.tracks.length, 2);
      expect(result.tracks[0].title, 'Track 1');
    });

    test('SoundcloudStreamResult fromJson', () {
      final json = <String, dynamic>{
        'url': 'https://stream.example.com/track.m3u8',
        'preset': 'aac_160k',
        'format': {'protocol': 'hls', 'mime_type': 'audio/aac'},
      };
      final result = SoundcloudStreamResult.fromJson(
        json,
        title: 'Test Track',
        artist: 'Test Artist',
        durationSeconds: 240,
        trackUrl: 'https://soundcloud.com/test/test-track',
      );
      expect(result.streamUrl, 'https://stream.example.com/track.m3u8');
      expect(result.preset, 'aac_160k');
      expect(result.protocol, 'hls');
      expect(result.title, 'Test Track');
      expect(result.durationSeconds, 240);
    });
  });
}