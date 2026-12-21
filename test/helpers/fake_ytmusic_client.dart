import 'package:jaylircy/data/ytmusic/ytmusic_client.dart';

/// Fake YtMusicClient yang membedakan response per endpoint/browseId/continuation.
///
/// Key format:
/// - 'next', 'player', 'search', 'music/get_search_suggestions'
/// - 'browse:<browseId>'
/// - 'browse:continuation:<continuation>'
class FakeYtMusicClientMultiple extends YtMusicClient {
  FakeYtMusicClientMultiple(
    this.responses, {
    this.failingKeys = const <String>{},
    this.playerResponses,
  });

  final Map<String, Map<String, dynamic>> responses;
  final Set<String> failingKeys;

  /// Respons berurutan untuk endpoint 'player' (fallback multi-client).
  /// Bila null, 'player' selalu memakai responses['player'] (perilaku lama).
  final List<Map<String, dynamic>>? playerResponses;
  final List<String> endpoints = <String>[];
  final List<Map<String, dynamic>> bodies = <Map<String, dynamic>>[];
  final List<String?> userAgents = <String?>[];
  final List<Map<String, String>?> extraHeadersList = <Map<String, String>?>[];
  final List<Map<String, String>?> queryParamsList = <Map<String, String>?>[];

  @override
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    String? userAgent,
    Map<String, String>? extraHeaders,
    Map<String, String>? queryParams,
  }) async {
    endpoints.add(endpoint);
    bodies.add(body);
    userAgents.add(userAgent);
    extraHeadersList.add(extraHeaders);
    queryParamsList.add(queryParams);
    if (endpoint == 'player' && playerResponses != null) {
      final queue = playerResponses!;
      if (queue.isEmpty) throw StateError('No more player responses');
      return queue.removeAt(0);
    }
    final key = _keyFor(endpoint, body);
    if (failingKeys.contains(key)) {
      throw Exception('network failure: $key');
    }
    final response = responses[key];
    if (response == null) {
      throw StateError('Unexpected response key: $key');
    }
    return response;
  }

  static String _keyFor(String endpoint, Map<String, dynamic> body) {
    if (endpoint != 'browse') return endpoint;
    final continuation = body['continuation'];
    if (continuation != null) {
      return 'browse:continuation:$continuation';
    }
    return 'browse:${body['browseId']}';
  }

  Map<String, dynamic> bodyFor(String endpoint) =>
      bodies[endpoints.indexOf(endpoint)];
}
