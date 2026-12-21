import 'package:dio/dio.dart';

/// Error untuk modul metadata Spotify (Deezer/iTunes/oEmbed).
class SpotifyMetaException implements Exception {
  final String message;
  final String
      type; // 'network' | 'timeout' | 'http' | 'parse' | 'invalidInput'
  final int? statusCode;

  const SpotifyMetaException(
    this.message, {
    this.type = 'unknown',
    this.statusCode,
  });

  @override
  String toString() =>
      'SpotifyMetaException($type${statusCode != null ? ' $statusCode' : ''}): $message';
}

/// Mapping DioException ke SpotifyMetaException.
SpotifyMetaException metaExceptionFromDio(DioException error) {
  final String type;
  if (error.type == DioExceptionType.connectionTimeout ||
      error.type == DioExceptionType.receiveTimeout ||
      error.type == DioExceptionType.sendTimeout) {
    type = 'timeout';
  } else if (error.type == DioExceptionType.connectionError) {
    type = 'network';
  } else if (error.type == DioExceptionType.badResponse) {
    type = 'http';
  } else {
    type = 'network';
  }
  return SpotifyMetaException(
    error.message ?? error.type.name,
    type: type,
    statusCode: error.response?.statusCode,
  );
}
