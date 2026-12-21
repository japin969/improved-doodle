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
  });

  final Map<String, Map<String, dynamic>> responses;
  final Set<String> failingKeys;
  final List<String> endpoints = <String>[];
  final List<Map<String, dynamic>> bodies = <Map<String, dynamic>>[];
  final List<String?> userAgents = <String?>[];

  @override
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    String? userAgent,
  }) async {
    endpoints.add(endpoint);
    bodies.add(body);
    userAgents.add(userAgent);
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
