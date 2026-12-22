import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/models/audio_item.dart';
import '../../data/models/playback_state.dart';
import '../../data/models/yt_play_result.dart';
import '../../data/ytmusic/ytmusic_api.dart';
import '../../data/ytmusic/ytmusic_constants.dart';
import '../../services/audio_channel.dart';

/// Profile screen (Fase 8).
///
/// TEMPORARY DEBUG BUTTON: dipakai hanya untuk verifikasi audio di HP fisik
/// (tombol "DEBUG: Play Test Track"). Tombol ini akan DIHAPUS/diganti di
/// Fase 9 dengan UI Home/Search/Player lengkap. Jangan dipakai di production.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const String _testVideoId =
      'fJ9rUzIMcZQ'; // Rick Astley - Never Gonna Give You Up
  static const String _testVideoId2 =
      'dQw4w9WgXcQ'; // alternatif (juga Rick Astley)

  late final StreamSubscription<PlaybackState> _stateSub;
  PlaybackState _liveState = const PlaybackState();
  String _status = 'Belum diuji';
  String _debugInfo = '—';

  @override
  void initState() {
    super.initState();
    // Subscribe sekali ke stream state native; dispose di dispose().
    _stateSub = AudioChannel.stateStream.listen((PlaybackState s) {
      if (!mounted) return;
      setState(() => _liveState = s);
    }, onError: (Object e) {
      if (!mounted) return;
      setState(() => _status = 'Stream error: $e');
    });
  }

  @override
  void dispose() {
    _stateSub.cancel();
    super.dispose();
  }

  Future<void> _playTestTrack(String videoId) async {
    setState(() => _status = 'Fetching playTrack ($videoId)...');
    try {
      final api = YtMusicApi();
      final result = await api.playTrack(videoId);
      _debugInfo = _diagnostics(result);
      if (!result.hasStream || result.streamUrl == null) {
        setState(() => _status = 'ERROR: no streamUrl (lihat debug di bawah)');
        return;
      }
      setState(() => _status = 'Initializing audio channel...');
      await AudioChannel.setQueue(
        <AudioItem>[
          AudioItem(
            url: result.streamUrl!,
            videoId: result.videoId,
            title: result.title ?? 'Unknown',
            artist: result.artist ?? 'Unknown',
            thumbnail: result.banner,
          ),
        ],
        userAgent: YtMusicConstants.defaultUserAgent,
      );
      await AudioChannel.play();
      setState(
          () => _status = 'Playing — listen! (${result.title ?? videoId})');
    } catch (e) {
      setState(() => _status = 'ERROR: $e');
    }
  }

  /// Ringkasan diagnostik playTrack untuk tombol debug:
  /// client pemenang, jumlah format audio, jumlah cipered, ada/tidak streamingData,
  /// dan error per client (kalau semua gagal).
  String _diagnostics(YtPlayResult result) {
    final buffer = StringBuffer()
      ..writeln('source=${result.successfulSource ?? '-'} '
          'formats=${result.audioFormats.length} '
          'ciphered=${result.cipheredCount} '
          'streamingData=${result.hasStreamingData}');
    if (result.debugErrors.isNotEmpty) {
      buffer.writeln('errors: ${result.debugErrors.join(' | ')}');
    }
    return buffer.toString();
  }

  String _liveText() {
    final s = _liveState;
    final pos = _formatMs(s.positionMs);
    final dur = _formatMs(s.durationMs);
    return 'live: playing=${s.isPlaying} buffering=${s.isBuffering} '
        'pos=$pos/$dur idx=${s.currentIndex}/${s.queueLength} '
        'repeat=${s.repeatMode} shuffle=${s.shuffleEnabled}'
        '${s.error != null ? ' error=${s.error}' : ''}';
  }

  static String _formatMs(int ms) {
    final total = ms ~/ 1000;
    final m = total ~/ 60;
    final s = total % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Profile',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'Fase 8: verifikasi audio via tombol debug di bawah (temporary, '
            'akan dihapus Fase 9).',
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _playTestTrack(_testVideoId),
            child: const Text('DEBUG: Play Test Track (fJ9rUzIMcZQ)'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => _playTestTrack(_testVideoId2),
            child: const Text('DEBUG: Play Test 2 (dQw4w9WgXcQ)'),
          ),
          const SizedBox(height: 16),
          Text('Status: $_status'),
          const SizedBox(height: 8),
          Text(
            _debugInfo,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
          const SizedBox(height: 8),
          Text(_liveText()),
        ],
      ),
    );
  }
}
