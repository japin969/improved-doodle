import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/yt_search_page.dart';
import '../../data/models/yt_track.dart';
import '../../data/ytmusic/ytmusic_api.dart';
import '../../services/playback_controller.dart';

/// State layar Home (daftar shelf dari YTMusic getHome + infinite scroll).
class HomeNotifier extends StateNotifier<List<YtSection>> {
  HomeNotifier() : super([]);

  final YtMusicApi _api = YtMusicApi();
  String? _nextContinuation;
  bool _hasMore = true;

  @override
  Future<List<YtSection>> build() async => _fetchSection();

  Future<List<YtSection>> _fetchSection() async {
    final page = await _api.browsePage('FEmusic_home', continuation: _nextContinuation);
    _nextContinuation = page.nextContinuation;
    _hasMore = page.hasMore;
    return page.shelves;
  }

  /// Muat ulang dari awal (digunakan pull-to-refresh).
  Future<void> refresh() async {
    _nextContinuation = null;
    _hasMore = true;
    state = await _fetchSection();
  }

  /// Muat lebih banyak section (digunakan infinite scroll horizontal).
  Future<void> loadMore() async {
    if (!_hasMore || _nextContinuation == null) return;
    final added = await _api.browsePage('FEmusic_home', continuation: _nextContinuation);
    _nextContinuation = added.nextContinuation;
    _hasMore = added.hasMore;
    state = [...state, ...added.shelves];
  }

  bool get hasMore => _hasMore;

  /// Dipakai oleh tiap shelf saat scroll mendekati ujung (infinite scroll).
  void onShelfScrollEnd(ScrollMetrics metrics) {
    if (!_hasMore || _nextContinuation == null) return;
    final nearEnd =
        metrics.pixels >= metrics.maxScrollExtent - 250 &&
            metrics.maxScrollExtent > 0;
    if (nearEnd) loadMore();
  }
}

final homeProvider =
    StateNotifierProvider<HomeNotifier, List<YtSection>>((ref) => HomeNotifier());
