/// Exception untuk error API SoundCloud.
class SoundcloudException implements Exception {
  final String message;
  final int? statusCode;
  final String? responseBody;

  const SoundcloudException(this.message,
      {this.statusCode, this.responseBody});

  @override
  String toString() => 'SoundcloudException: $message'
      '${statusCode != null ? ' (status: $statusCode)' : ''}';
}