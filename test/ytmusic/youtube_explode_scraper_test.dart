import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/yt_audio_format.dart';
import 'package:jaylircy/data/ytmusic/youtube_explode_scraper.dart';

YtAudioFormat _aStream({
  required String url,
  required bool isMp4,
  required int bitrate,
}) =>
    YtAudioFormat(
      url: url,
      mimeType: isMp4 ? 'audio/mp4' : 'audio/webm',
      bitrate: bitrate,
      audioQuality: '${bitrate ~/ 1000}k',
    );

void main() {
  group('YoutubeExplodeScraper.fetchStreamData', () {
    test(
        'manifest 3 audio streams -> 3 formats, urutan m4a bitrate desc, streamUrl = m4a tertinggi',
        () async {
      final scraper =
          YoutubeExplodeScraper.withFetch((String id) async => <YtAudioFormat>[
                _aStream(
                    url: 'https://example.com/m4a-128k',
                    isMp4: true,
                    bitrate: 128000),
                _aStream(
                    url: 'https://example.com/webm-160k',
                    isMp4: false,
                    bitrate: 160000),
                _aStream(
                    url: 'https://example.com/m4a-256k',
                    isMp4: true,
                    bitrate: 256000),
              ]);

      final result = await scraper.fetchStreamData('x');

      expect(result, isNotNull);
      expect(result!.audioFormats, hasLength(3));
      expect(result.streamUrl, 'https://example.com/m4a-256k');
      // Urutan: m4a 256k, m4a 128k, webm 160k
      expect(result.audioFormats[0].url, 'https://example.com/m4a-256k');
      expect(result.audioFormats[0].mimeType, 'audio/mp4');
      expect(result.audioFormats[0].bitrate, 256000);
      expect(result.audioFormats[1].url, 'https://example.com/m4a-128k');
      expect(result.audioFormats[1].mimeType, 'audio/mp4');
      expect(result.audioFormats[2].url, 'https://example.com/webm-160k');
      expect(result.audioFormats[2].mimeType, 'audio/webm');
    });

    test('format kosong -> return null', () async {
      final scraper = YoutubeExplodeScraper.withFetch(
        (String id) async => <YtAudioFormat>[],
      );

      final result = await scraper.fetchStreamData('x');

      expect(result, isNull);
    });

    test('fetch formats throw -> return null', () async {
      final scraper = YoutubeExplodeScraper.withFetch(
        (String id) async => throw Exception('network failure'),
      );

      final result = await scraper.fetchStreamData('x');

      expect(result, isNull);
    });

    test('metadata fetch gagal -> formats tetap return, title/artist null',
        () async {
      final scraper =
          YoutubeExplodeScraper.withFetch((String id) async => <YtAudioFormat>[
                _aStream(
                    url: 'https://example.com/m4a-128k',
                    isMp4: true,
                    bitrate: 128000),
              ]);

      final result = await scraper.fetchStreamData('x');

      expect(result, isNotNull);
      expect(result!.audioFormats, hasLength(1));
      expect(result.streamUrl, 'https://example.com/m4a-128k');
      // withFetch -> _yt null, jadi video.get dilewati; title/artist null.
      expect(result.title, isNull);
      expect(result.artist, isNull);
      expect(result.thumbnails, isEmpty);
    });
  });
}
