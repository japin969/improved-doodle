/// Exception untuk error API ADMUSIFY.
class AdmusifyException implements Exception {
  final String message;
  final int? statusCode;
  final String? responseBody;

  const AdmusifyException(this.message,
      {this.statusCode, this.responseBody});

  @override
  String toString() => 'AdmusifyException: $message'
      '${statusCode != null ? ' (status: $statusCode)' : ''}';
}