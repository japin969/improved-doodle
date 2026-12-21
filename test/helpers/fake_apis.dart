import 'package:jaylircy/data/models/deezer_track.dart';
import 'package:jaylircy/data/models/yt_search_page.dart';
import 'package:jaylircy/data/spotify_meta/spotify_meta_api.dart';
import 'package:jaylircy/data/spotify_meta/spotify_meta_exception.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_client.dart';

class NoopYtMusicClient extends YtMusicClient {
  @override
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    String? userAgent,
    Map<String, String>? extraHeaders,
    Map<String, String>? queryParams,
  }) async {
    throw StateError('NoopYtMusicClient.post should not be called');
  }
}

class FakeYtMusicApi extends YtMusicApi {
  FakeYtMusicApi(this.response) : super(client: NoopYtMusicClient());

  YtSearchPage response;
  final List<Map<String, dynamic>> calls = [];
  bool shouldThrow = false;
  Object? throwWith;

  @override
  Future<YtSearchPage> searchPage(
    String query, {
    String filter = 'all',
    String? continuation,
  }) async {
    calls.add({'query': query, 'filter': filter, 'continuation': continuation});
    if (shouldThrow) {
      throw throwWith ??
          YtMusicException(message: 'fake failure', type: 'network');
    }
    return response;
  }
}

class FakeSpotifyMetaApi extends SpotifyMetaApi {
  FakeSpotifyMetaApi() : super();

  List<DeezerTrack> response = const <DeezerTrack>[];
  final List<String> calls = [];
  bool shouldThrow = false;
  Object? throwWith;

  @override
  Future<List<DeezerTrack>> searchSpotify(
    String query, {
    int limit = 10,
  }) async {
    calls.add(query);
    if (shouldThrow) {
      throw throwWith ??
          const SpotifyMetaException('fake failure', type: 'network');
    }
    return response;
  }
}
