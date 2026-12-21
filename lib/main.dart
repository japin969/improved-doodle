import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'services/audio_channel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await AudioChannel.initialize();
  } catch (e) {
    // Jangan block startup kalau channel gagal (misal native belum siap).
    debugPrint('AudioChannel.initialize failed: $e');
  }
  runApp(const ProviderScope(child: JaylircyApp()));
}
