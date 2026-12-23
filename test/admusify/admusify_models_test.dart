import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/admusify/admusify_search_result.dart';
import 'package:jaylircy/data/admusify/admusify_section.dart';
import 'package:jaylircy/data/admusify/admusify_stream_result.dart';
import 'package:jaylircy/data/admusify/admusify_lyrics_result.dart';

void main() {
  group('Admusify models', () {
    test('AdmusifySong fromJson/toJson roundtrip', () {
      final json = <String, dynamic>{
        'id': 'adm_123',
        'title': 'Test Song',
        'artist': 'Test Artist',
        'album': 'Test Album',
        'cover': 'https://example.com/cover.jpg',
        'duration': 240,
        'year': 2024,
        'preview': 'https://example.com/preview.mp3',
        'source': 'admusify',
      };
      final song = AdmusifySong.fromJson(json);
      expect(song.id, 'adm_123');
      expect(song.title, 'Test Song');
      expect(song.artist, 'Test Artist');
      expect(song.album, 'Test Album');
      expect(song.cover, 'https://example.com/cover.jpg');
      expect(song.duration, 240);
      expect(song.year, 2024);
      expect(song.preview, 'https://example.com/preview.mp3');
      expect(song.source, 'admusify');

      final back = song.toJson();
      expect(back['id'], 'adm_123');
      expect(back['title'], 'Test Song');
      expect(back['album'], 'Test Album');
      expect(back['duration'], 240);
    });

    test('AdmusifySong fromJson with missing optional fields', () {
      final json = <String, dynamic>{
        'id': 'adm_456',
        'title': 'Minimal Song',
        'artist': 'Minimal Artist',
      };
      final song = AdmusifySong.fromJson(json);
      expect(song.id, 'adm_456');
      expect(song.title, 'Minimal Song');
      expect(song.artist, 'Minimal Artist');
      expect(song.album, isNull);
      expect(song.cover, isNull);
      expect(song.duration, isNull);
      expect(song.year, isNull);
      expect(song.preview, isNull);
      expect(song.source, isNull);
    });

    test('AdmusifyAlbum fromJson', () {
      final json = <String, dynamic>{
        'id': 'alb_1',
        'title': 'Album Title',
        'artist': 'Album Artist',
        'cover': 'https://example.com/album.jpg',
        'year': 2023,
        'trackCount': 12,
      };
      final album = AdmusifyAlbum.fromJson(json);
      expect(album.id, 'alb_1');
      expect(album.title, 'Album Title');
      expect(album.artist, 'Album Artist');
      expect(album.cover, 'https://example.com/album.jpg');
      expect(album.year, 2023);
      expect(album.trackCount, 12);
    });

    test('AdmusifyArtist fromJson', () {
      final json = <String, dynamic>{
        'id': 'art_1',
        'name': 'Artist Name',
        'cover': 'https://example.com/artist.jpg',
        'count': 5,
      };
      final artist = AdmusifyArtist.fromJson(json);
      expect(artist.id, 'art_1');
      expect(artist.name, 'Artist Name');
      expect(artist.cover, 'https://example.com/artist.jpg');
      expect(artist.count, 5);
    });

    test('AdmusifySearchResult fromJson', () {
      final json = <String, dynamic>{
        'query': 'test query',
        'songs': [
          {'id': 's1', 'title': 'Song 1', 'artist': 'Artist 1'},
          {'id': 's2', 'title': 'Song 2', 'artist': 'Artist 2', 'duration': 180},
        ],
        'albums': [
          {'id': 'a1', 'title': 'Album 1', 'artist': 'Artist 1'},
        ],
        'artists': [
          {'id': 'ar1', 'name': 'Artist 1'},
        ],
        'source': 'admusify',
      };
      final result = AdmusifySearchResult.fromJson(json);
      expect(result.query, 'test query');
      expect(result.songs.length, 2);
      expect(result.songs[0].title, 'Song 1');
      expect(result.songs[1].duration, 180);
      expect(result.albums.length, 1);
      expect(result.artists.length, 1);
      expect(result.source, 'admusify');
    });

    test('AdmusifySection fromJson', () {
      final json = <String, dynamic>{
        'key': 'trending',
        'label': 'Trending Indonesia',
        'songs': [
          {'id': 's1', 'title': 'Song 1', 'artist': 'Artist 1', 'duration': 200},
          {'id': 's2', 'title': 'Song 2', 'artist': 'Artist 2'},
        ],
      };
      final section = AdmusifySection.fromJson(json);
      expect(section.key, 'trending');
      expect(section.label, 'Trending Indonesia');
      expect(section.songs.length, 2);
      expect(section.songs[0].duration, 200);
    });

    test('AdmusifyStreamResult full true with urls -> isPlayable true', () {
      final json = <String, dynamic>{
        'full': true,
        'urls': ['https://stream.example.com/track.m4a'],
        'duration': 240,
        'source': 'admusify',
        'resolvedTitle': 'Resolved Title',
        'resolvedArtist': 'Resolved Artist',
        'audio': 'https://stream.example.com/track.m4a',
      };
      final result = AdmusifyStreamResult.fromJson(json);
      expect(result.full, isTrue);
      expect(result.urls, hasLength(1));
      expect(result.isPlayable, isTrue);
      expect(result.duration, 240);
      expect(result.resolvedTitle, 'Resolved Title');
    });

    test('AdmusifyStreamResult full false -> isPlayable false', () {
      final json = <String, dynamic>{
        'full': false,
        'urls': ['https://preview.example.com/preview.mp3'],
        'duration': 30,
        'source': 'admusify',
        'audio': 'https://preview.example.com/preview.mp3',
      };
      final result = AdmusifyStreamResult.fromJson(json);
      expect(result.full, isFalse);
      expect(result.isPlayable, isFalse);
    });

    test('AdmusifyStreamResult empty urls -> isPlayable false', () {
      final json = <String, dynamic>{
        'full': true,
        'urls': <String>[],
        'duration': 240,
        'source': 'admusify',
      };
      final result = AdmusifyStreamResult.fromJson(json);
      expect(result.isPlayable, isFalse);
    });

    test('AdmusifyLyricsResult fromJson synced', () {
      final json = <String, dynamic>{
        'found': true,
        'synced': true,
        'lines': [
          {'t': 0, 'text': 'Line 1'},
          {'t': 5, 'text': 'Line 2'},
        ],
      };
      final result = AdmusifyLyricsResult.fromJson(json);
      expect(result.found, isTrue);
      expect(result.synced, isTrue);
      expect(result.lines.length, 2);
      expect(result.lines[0].t, 0);
      expect(result.lines[0].text, 'Line 1');
    });

    test('AdmusifyLyricsResult fromJson plain text', () {
      final json = <String, dynamic>{
        'found': true,
        'synced': false,
        'lines': [],
        'text': 'Plain lyrics text\nLine 2',
      };
      final result = AdmusifyLyricsResult.fromJson(json);
      expect(result.found, isTrue);
      expect(result.synced, isFalse);
      expect(result.lines, isEmpty);
      expect(result.text, 'Plain lyrics text\nLine 2');
    });
  });
}