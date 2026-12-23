import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/yt_section.dart';
import '../../data/models/yt_track.dart';
import '../../data/ytmusic/ytmusic_api.dart';
import '../../services/playback_controller.dart';
import 'widgets/home_shelf.dart';
import 'widgets/skeleton_shelf.dart';

/// API YTMusic bisa di-override di test (fake home offline).
final ytmusicApiProvider = Provider<YtMusicApi>((ref) => YtMusicApi());

/// State layar Home: shelf dari getHome() + append continuation.
class HomeNotifier extends AsyncNotifier<List<YtSection>> {
  YtMusicApi get _api => ref.read(ytmusicApiProvider);
  String? _nextContinuation;
  bool _hasMore = true;
  bool _loadingMore = false;

  @override
  Future<List<YtSection>> build() async {
    _nextContinuation = null;
    _hasMore = true;
    _loadingMore = false;
    final page = await _api.getHome();
    return page.sections;
  }

  /// Muat ulang dari awal (pull-to-refresh / retry).
  Future<void> refresh() async {
    _nextContinuation = null;
    _hasMore = true;
    _loadingMore = false;
    try {
      final page = await _api.getHome();
      state = AsyncData<List<YtSection>>(page.sections);
    } catch (error, stackTrace) {
      state = AsyncError<List<YtSection>>(error, stackTrace);
    }
  }

  /// Ambil halaman berikutnya dan append shelf.
  Future<void> loadMore() async {
    if (_loadingMore || !_hasMore || _nextContinuation == null) return;
    _loadingMore = true;
    try {
      final page = await _api.browsePage(
        'FEmusic_home',
        continuation: _nextContinuation,
      );
      _nextContinuation = page.nextContinuation;
      _hasMore = page.hasMore;
      final current = state.valueOrNull ?? const <YtSection>[];
      state = AsyncData<List<YtSection>>([...current, ...page.sections]);
    } catch (_) {
      // Biarkan shelf yang sudah ada; user bisa scroll/refresh ulang.
    } finally {
      _loadingMore = false;
    }
  }
}

final homeProvider = AsyncNotifierProvider<HomeNotifier, List<YtSection>>(
  HomeNotifier.new,
);

/// Layar Home live dari YTMusic: header, pull-to-refresh, shelf horizontal,
/// skeleton shimmer saat loading, error + retry.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) {
    return ref.read(homeProvider.notifier).refresh();
  }

  void _play(BuildContext context, WidgetRef ref, YtTrack track) {
    if (!track.hasVideoId) {
      _showGlassSnack(context, 'Detail "${track.title}" coming soon');
      return;
    }
    ref
        .read(playbackControllerProvider.notifier)
        .playTrack(
          videoId: track.videoId!,
          title: track.title,
          artist: track.subtitle,
          thumbnail: track.banner,
        )
        .then((bool ok) {
      if (!ok && context.mounted) {
        _showGlassSnack(context, 'Gagal memutar lagu');
      }
    });
  }

  static void _showGlassSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.surfaceElevated,
          content: Row(
            children: <Widget>[
              const Icon(
                CupertinoIcons.info_circle,
                color: AppTheme.accent2,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: AppTheme.textOnDark,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Widget _header() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Home',
            style: TextStyle(
              color: AppTheme.textOnDark,
              fontWeight: FontWeight.bold,
              fontSize: 28,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Jaylircy · dari YTMusic',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _loading() {
    return SliverFillRemaining(
      child: SingleChildScrollView(
        child: Column(
          children: List<Widget>.generate(
            3,
            (_) => const SkeletonShelf(),
          ),
        ),
      ),
    );
  }

  Widget _error(Object error, WidgetRef ref) {
    return SliverFillRemaining(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: AppTheme.cardDecoration,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  CupertinoIcons.exclamationmark_triangle,
                  color: AppTheme.textSecondary,
                  size: 40,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Gagal memuat beranda',
                  style: TextStyle(
                    color: AppTheme.textOnDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Coba muat ulang atau periksa koneksi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                CupertinoButton(
                  onPressed: () => ref.read(homeProvider.notifier).refresh(),
                  color: AppTheme.seed,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _empty() {
    return SliverFillRemaining(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: AppTheme.cardDecoration,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  CupertinoIcons.music_note,
                  color: AppTheme.textMuted,
                  size: 40,
                ),
                SizedBox(height: 10),
                Text(
                  'Belum ada konten',
                  style: TextStyle(
                    color: AppTheme.textOnDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(homeProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: RefreshIndicator(
        color: AppTheme.seed,
        onRefresh: () => _refresh(ref),
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(child: _header()),
            async.when(
              data: (List<YtSection> sections) {
                if (sections.isEmpty) return _empty();
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final section = sections[index];
                      return HomeShelf(
                        section: section,
                        onLoadMore: () =>
                            ref.read(homeProvider.notifier).loadMore(),
                        onItemTap: (track) => _play(context, ref, track),
                      );
                    },
                    childCount: sections.length,
                  ),
                );
              },
              loading: _loading,
              error: (Object error, StackTrace stackTrace) =>
                  _error(error, ref),
            ),
          ],
        ),
      ),
    );
  }
}
