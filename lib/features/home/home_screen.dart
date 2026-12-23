import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/ambient_background.dart';
import '../../data/models/yt_track.dart';
import '../../data/repositories/home_repository.dart';
import '../../services/performance_config.dart';
import '../../services/playback_controller.dart';
import '../../services/scroll_provider.dart';
import 'widgets/home_shelf.dart';
import 'widgets/skeleton_shelf.dart';

/// Provider HomeRepository.
final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository();
});

/// State layar Home: feed kaya multi-source (YTMusic + ADMUSIFY + SoundCloud + curated).
class HomeNotifier extends AsyncNotifier<HomeFeedPage> {
  HomeRepository get _repo => ref.read(homeRepositoryProvider);

  @override
  Future<HomeFeedPage> build() async {
    return _repo.getHomeFeed();
  }

  /// Muat ulang feed dari awal (pull-to-refresh).
  Future<void> refresh() async {
    try {
      state = AsyncData<HomeFeedPage>(await _repo.getHomeFeed(forceRefresh: true));
    } catch (error, stackTrace) {
      state = AsyncError<HomeFeedPage>(error, stackTrace);
    }
  }

  /// Append halaman YTMusic berikutnya (infinite scroll).
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.ytNextContinuation == null) return;

    try {
      final page = await _repo.getMoreYtMusic(current.ytNextContinuation!);
      state = AsyncData<HomeFeedPage>(page);
    } catch (_) {
      // Pertahankan shelf yang ada.
    }
  }
}

final homeProvider = AsyncNotifierProvider<HomeNotifier, HomeFeedPage>(
  HomeNotifier.new,
);

/// Layar Home premium iOS: multi-source feed (8-12 shelf), pull-to-refresh,
/// skeleton shimmer gelap, error/empty, tap → resolver playback.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) {
    return ref.read(homeProvider.notifier).refresh();
  }

  void _play(BuildContext context, WidgetRef ref, YtTrack track) {
    _showGlassSnack(context, 'Memuat lagu...');
    ref
        .read(playbackControllerProvider.notifier)
        .playYtTrack(track)
        .then((bool ok) {
      if (!ok && context.mounted) {
        _showGlassSnack(context, 'Gagal memuat lagu');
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

  Widget _header(WidgetRef ref) {
    final config = ref.watch(performanceConfigProvider);
    final mode = (config.value?.isLowEnd ?? false) ? 'Lite' : 'Standard';
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Beranda', style: AppTheme.largeTitle),
          const SizedBox(height: 6),
          Text(
            'Jaylircy · YTMusic + ADMUSIFY + SoundCloud · Mode $mode',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              height: 1.3,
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
          children: List<Widget>.generate(3, (_) => const SkeletonShelf()),
        ),
      ),
    );
  }

  Widget _error(WidgetRef ref) {
    return SliverFillRemaining(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: AppTheme.groupDecoration,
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
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 12),
                CupertinoButton(
                  onPressed: () => ref.read(homeProvider.notifier).refresh(),
                  color: AppTheme.accentPurple,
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
            decoration: AppTheme.groupDecoration,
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
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const AmbientBackground(),
          RefreshIndicator(
            color: AppTheme.accentPurple,
            onRefresh: () => _refresh(ref),
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                ref.read(scrollPixelsProvider.notifier).setPixels(
                      notification.metrics.pixels,
                    );
                return false;
              },
              child: CustomScrollView(
                slivers: <Widget>[
                  SliverToBoxAdapter(child: _header(ref)),
                  async.when(
                  data: (HomeFeedPage feed) {
                    final sections = feed.sections;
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
                  error: (Object error, StackTrace stackTrace) => _error(ref),
                ),
              ],
            ),
          ),
        ),
        ],
      ),
    );
  }
}