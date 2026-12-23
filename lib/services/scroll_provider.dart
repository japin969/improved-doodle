import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Status scroll: offset (pixels) + arah (scrollingDown).
class ScrollState {
  final double pixels;
  final bool scrollingDown;

  const ScrollState({required this.pixels, required this.scrollingDown});
}

/// Melacak offset scroll dan arah agar dock bawah dapat melipat saat
/// scroll ke bawah, dan mekar kembali saat scroll ke atas.
///
/// Setiap layar scrollable (Home/Search/Library/Profile) melaporkan offset
/// lewat NotificationListener<ScrollNotification> yang memanggil setPixels.
class ScrollNotifier extends StateNotifier<ScrollState> {
  ScrollNotifier()
      : super(const ScrollState(pixels: 0.0, scrollingDown: false));
  double _prev = 0.0;

  /// Dipanggil setiap kali offset scroll berubah. Threshold diatur oleh
  /// pemakai (collapsed saat scroll turun melewati header).
  void setPixels(double p) {
    final scrollingDown = p > _prev;
    state = ScrollState(pixels: p, scrollingDown: scrollingDown);
    _prev = p;
  }
}

/// Provider offset scroll global (dibaca MainScaffold untuk dock collapsible).
final scrollPixelsProvider =
    StateNotifierProvider<ScrollNotifier, ScrollState>(
  (ref) => ScrollNotifier(),
);