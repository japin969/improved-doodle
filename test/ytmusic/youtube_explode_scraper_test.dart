import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/ytmusic/youtube_explode_scraper.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

AudioOnlyStreamInfo _aStream({
  required int itag,
  required String url,
  required bool isMp4,
  required int bitrate,
}) =>
    AudioOnlyStreamInfo(
      tag: itag,
      url: Uri.parse(url),
      container: isMp4 ? StreamContainer.mp4 : StreamContainer.webM,
      bitrate: Bitrate(bitrate),
      size: FileSize(100000),
      audioCodec: isMp4 ? 'mp4a.40.2' : 'opus',
      qualityLabel: '${bitrate ~/ 1000}k',
    );

StreamManifest _manifest(List<AudioOnlyStreamInfo> streams) =>
    StreamManifest(streams);

void main() {
  group('YoutubeExplodeScraper.fetchStreamData', () {
    test('manifest 3 audio streams -> 3 formats, urutan m4a bitrate desc, streamUrl = m4a tertinggi',
        () async {
      final manifest = _manifest(<AudioOnlyStreamInfo>[
        _aStream(itag: 140, url: 'https://example.com/m4a-128k', isMp4: true, bitrate: 128000),
        _aStream(itag: 251, url: 'https://example.com/webm-160k', isMp4: false, bitrate: 160000),
        _aStream(itag: 141, url: 'https://example.com/m4a-256k', isMp4: true, bitrate: 256000),
      ]);
      final scraper = YoutubeExplodeScraper.withFetch(
        (String id) async => manifest,
      );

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

    test('manifest kosong -> return null', () async {
      final manifest = _manifest(<AudioOnlyStreamInfo>[]);
      final scraper = YoutubeExplodeScraper.withFetch(
        (String id) async => manifest,
      );

      final result = await scraper.fetchStreamData('x');

      expect(result, isNull);
    });

    test('fetch manifest throw -> return null', () async {
      final scraper = YoutubeExplodeScraper.withFetch(
        (String id) async => throw Exception('network failure'),
      );

      final result = await scraper.fetchStreamData('x');

      expect(result, isNull);
    });

    test('metadata fetch gagal (video.get throw) -> formats tetap return, title/artist null',
        () async {
      final manifest = _manifest(<AudioOnlyStreamInfo>[
        _aStream(itag: 140, url: 'https://example.com/m4a-128k', isMp4: true, bitrate: 128000),
      ]);
      // withFetch -> _yt null, jadi video.get dilewati; formats tetap kembali.
      final scraper = YoutubeExplodeScraper.withFetch(
        (String id) async => manifest,
      );

      final result = await scraper.fetchStreamData('x');

      expect(result, isNotNull);
      expect(result!.audioFormats, hasLength(1));
      expect(result.streamUrl, 'https://example.com/m4a-128k');
      expect(result.title, isNull);
      expect(result.artist, isNull);
      expect(result.thumbnails, isEmpty);
    });
  });
}
