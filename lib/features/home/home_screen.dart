import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/yt_section.dart';
import '../../data/models/yt_track.dart';
import '../../data/ytmusic/ytmusic_api.dart';
import '../../services/playback_controller.dart';

/// State layar Home (daftar shelf dari YTMusic getHome + infinite scroll).
class HomeNotifier extends AsyncNotifier<List<YtSection>> {
  HomeNotifier();

  final YtMusicApi _api = YtMusicApi();
  String? _nextContinuation;
  bool _hasMore = true;

  @override
  Future<List<YtSection>> build() async => _fetchSection();

  Future<List<YtSection>> _fetchSection() async {
    final page = await _api.browsePage(
      'FEmusic_home',
      continuation: _nextContinuation,
    );
    _nextContinuation = page.nextContinuation;
    _hasMore = page.hasMore;
    return page.sections;
  }

  /// Muat ulang dari awal (digunakan pull-to-refresh).
  Future<void> refresh() async {
    _nextContinuation = null;
    _hasMore = true;
    state = AsyncValue.data(await _fetchSection());
  }

  /// Muat lebih banyak section (digunakan infinite scroll horizontal).
  Future<void> loadMore() async {
    if (!_hasMore || _nextContinuation == null) return;
    final added = await _api.browsePage(
      'FEmusic_home',
      continuation: _nextContinuation,
    );
    _nextContinuation = added.nextContinuation;
    _hasMore = added.hasMore;
    state = AsyncValue.data([...?state.value, ...added.sections]);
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
    AsyncNotifierProvider<HomeNotifier, List<YtSection>>((ref) => HomeNotifier(ref));

/// Skeletontas tunggal (bar gelap berdenyut halus, tanpa paket tambahan).
class SkeletonBar extends StatefulWidget {
  const SkeletonBar({super.key, this.height = 16, this.width = double.infinity});

  final double height;
  final double width;

  @override
  State<SkeletonBar> createState() => _SkeletonBarState();
}

class _SkeletonBarState extends State<SkeletonBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = _c.value;
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(6),
        gradient: LinearGradient(
          colors: [
            AppTheme.surfaceElevated,
            AppTheme.surfaceElevated.withAlpha(128),
            AppTheme.surfaceElevated,
          ],
          stops: const [0.0, 0.5, 1.0],
          transform: GradientRotation(v * 3.14159 * 2),
        ),
      ),
    );
  }
}

/// Skeletontas satu shelf (3 item tampilan).
class SkeletonShelfItem extends StatelessWidget {
  const SkeletonShelfItem({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 156,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SkeletonBar(height: 140, width: 140),
          SizedBox(height: 8),
          SkeletonBar(height: 14, width: 120),
          SizedBox(height: 4),
          SkeletonBar(height: 12, width: 90),
        ],
      ),
    );
  }
}

/// Judul section shelf.
class HomeShelfTitle extends StatelessWidget {
  const HomeShelfTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Text(
        title,
        style: const TextStyle(
          color: AppTheme.textOnDark,
          fontWeight: FontWeight.w700,
          fontSize: 17,
        ),
      ),
    );
  }
}

/// Kartu item track horizontal di shelf.
class HomeTrackCard extends StatelessWidget {
  const HomeTrackCard({super.key, required this.track, required this.onTap});

  final YtTrack track;
  final VoidCallback onTap;

  String _thumbUrl() {
    if (track.thumbnails.isNotEmpty) {
      final best = track.thumbnails.reduce(
        (a, b) => (a.width ?? 0) * (a.height ?? 0) >=
                (b.width ?? 0) * (b.height ?? 0)
            ? a
            : b,
      );
      return best.url;
    }
    return track.banner ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final url = _thumbUrl();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(left: 16, right: 4, bottom: 8),
        child: RepaintBoundary(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.albumRadius),
                child: CachedNetworkImage(
                  url.isEmpty
                      ? 'https://via.placeholder.com/140x140/1A1A24/8A8A99?text=No+Image'
                      : url,
                  width: 140,
                  height: 140,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    width: 140,
                    height: 140,
                    color: AppTheme.surfaceElevated,
                    alignment: Alignment.center,
                    child: const Icon(CupertinoIcons.music_note,
                        color: AppTheme.textMuted, size: 32),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textOnDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                track.subtitle.isNotEmpty ? track.subtitle : '-',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Layar Home: daftar shelf horizontal dari YTMusic getHome,
/// pull-to-refresh, infinite scroll per shelf, skeleton saat loading.
class HomeScreen extends ConsumerWidget {
  HomeScreen({super.key});

  Future<void> _onRefresh(WidgetRef ref) async {
    await ref.read(homeProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(homeProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: RefreshIndicator(
        color: AppTheme.seed,
        onRefresh: () => _onRefresh(ref),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Home',
                        style: TextStyle(
                            color: AppTheme.textOnDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 24)),
                    const SizedBox(height: 2),
                    Text('Jaylircy — browsing terpadu dari YTMusic',
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ),
            async.when(
              data: (sections) {
                if (sections.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(CupertinoIcons.music_note,
                              color: AppTheme.textMuted, size: 48),
                          const SizedBox(height: 12),
                          Text('Belum ada konten',
                              style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 15)),
                        ],
                      ),
                    ),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final section = sections[index];
                      return HomeShelf(
                        section: section,
                        onShelfScrollEnd: (m) =>
                            ref.read(homeProvider.notifier).onShelfScrollEnd(m),
                      );
                    },
                    childCount: sections.length,
                  ),
                );
              },
              loading: () => SliverFillRemaining(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    3,
                    (_) => const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: SkeletonShelfItem(),
                    ),
                  ),
                ),
              ),
              error: (e, st) => SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(CupertinoIcons.exclamationmark_triangle,
                          color: AppTheme.textSecondary, size: 40),
                      const SizedBox(height: 8),
                      Text('Gagal memuat beranda',
                          style: const TextStyle(
                              color: AppTheme.textOnDark,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      CupertinoButton(
                        onPressed: () =>
                            ref.read(homeProvider.notifier).refresh(),
                        color: AppTheme.seed,
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu shelf horizontal dengan ScrollController (infinite scroll saat dekat ujung).
class HomeShelf extends ConsumerWidget {
  const HomeShelf({
    super.key,
    required this.section,
    required this.onShelfScrollEnd,
  });

  final YtSection section;
  final void Function(ScrollMetrics) onShelfScrollEnd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeShelfTitle(title: section.title),
        SizedBox(
          height: 190,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: section.items.length,
            itemBuilder: (context, i) {
              final track = section.items[i];
              return HomeTrackCard(
                track: track,
                onTap: () => _onTap(track, ref, context),
              );
            },
          ),
        ),
      ],
    );
  }

  void _onTap(YtTrack track, WidgetRef ref, BuildContext context) {
    if (track.hasVideoId) {
      ref.read(playbackControllerProvider.notifier).playTrack(
        videoId: track.videoId!,
        title: track.title,
        artist: track.subtitle,
        thumbnail: track.banner,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.surfaceElevated,
          content: Row(
            children: [
              const Icon(CupertinoIcons.info_circle,
                  color: AppTheme.accent2, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Detail "${track.title}" akan hadir di Fase 10',
                    style: const TextStyle(color: AppTheme.textOnDark)),
              ),
            ],
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
