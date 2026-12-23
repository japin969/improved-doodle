import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/ambient_background.dart';
import '../../data/models/yt_browse_page.dart';
import '../../data/models/yt_search_page.dart';
import '../../data/models/yt_section.dart';
import '../../data/models/yt_track.dart';
import '../../data/ytmusic/ytmusic_api.dart';
import '../../services/performance_config.dart';
import '../../services/playback_controller.dart';
import 'widgets/home_shelf.dart';
import 'widgets/skeleton_shelf.dart';

/// API YTMusic bisa di-override di test (fake home offline).
final ytmusicApiProvider = Provider<YtMusicApi>((ref) => YtMusicApi());

/// State layar Home: feed kaya (home + charts + curated searches), dedupe,
/// playable-first, lalu append continuation via loadMore.
class HomeNotifier extends AsyncNotifier<List<YtSection>> {
  YtMusicApi get _api => ref.read(ytmusicApiProvider);
  String? _nextContinuation;
  bool _hasMore = true;
  bool _loadingMore = false;

  @override
  Future<List<YtSection>> build() async {
    _reset();
    return _fetchFeed();
  }

  /// Muat ulang feed dari awal (pull-to-refresh / retry).
  Future<void> refresh() async {
    _reset();
    try {
      state = AsyncData<List<YtSection>>(await _fetchFeed());
    } catch (error, stackTrace) {
      state = AsyncError<List<YtSection>>(error, stackTrace);
    }
  }

  /// Append halaman home berikutnya (infinite scroll).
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
      state = AsyncData<List<YtSection>>(
        _dedupeSections(<YtSection>[...current, ...page.sections]),
      );
    } catch (_) {
      // Pertahankan shelf yang ada; user bisa scroll/refresh ulang.
    } finally {
      _loadingMore = false;
    }
  }

  void _reset() {
    _nextContinuation = null;
    _hasMore = true;
    _loadingMore = false;
  }

  Future<List<YtSection>> _fetchFeed() async {
    final pages = await Future.wait<YtBrowsePage>(<Future<YtBrowsePage>>[
      _api.getHome(),
      _api.getCharts(),
    ]);
    final home = pages[0];
    final charts = pages[1];
    _nextContinuation = home.nextContinuation;
    _hasMore = home.hasMore;

    var sections = _dedupeSections(<YtSection>[
      ...home.sections,
      ...charts.sections,
    ]);

    final playableShelves =
        sections.where((s) => s.items.any((i) => i.hasVideoId)).length;
    if (sections.length < 5 || playableShelves < 4) {
      final curated = await Future.wait<YtSearchPage>(<Future<YtSearchPage>>[
        _api.searchPage('Lagu Populer Indonesia 2025', filter: 'songs'),
        _api.searchPage('Hits Internasional', filter: 'songs'),
        _api.searchPage('Lo-fi Chill', filter: 'songs'),
      ]);
      sections = _dedupeSections(<YtSection>[
        ...sections,
        ..._shelvesFromSearches(curated),
      ]);
    }

    // Jamin minimal 5 shelf (janggal API sangat sepi).
    if (sections.length < 5) {
      final extra = await Future.wait<YtSearchPage>(<Future<YtSearchPage>>[
        _api.searchPage('Coffee House', filter: 'songs'),
        _api.searchPage('Tulus', filter: 'songs'),
      ]);
      sections = _dedupeSections(<YtSection>[
        ...sections,
        ..._shelvesFromSearches(extra),
      ]);
    }

    sections = _sortPlayableFirst(_dedupeSections(sections));
    if (sections.length > 8) sections = sections.take(8).toList();
    return sections;
  }

  List<YtSection> _shelvesFromSearches(List<YtSearchPage> pages) {
    final result = <YtSection>[];
    for (final page in pages) {
      final tracks = <YtTrack>[
        ...page.items,
        ...page.shelves.expand((shelf) => shelf.items),
      ].where((t) => t.hasVideoId).toList();
      final dedup = _dedupTracks(tracks);
      if (dedup.isEmpty) continue;
      result.add(YtSection(title: page.query, items: dedup));
    }
    return result;
  }

  List<YtSection> _sortPlayableFirst(List<YtSection> sections) {
    final playable = <YtSection>[];
    final other = <YtSection>[];
    for (final section in sections) {
      if (section.items.any((item) => item.hasVideoId)) {
        playable.add(section);
      } else {
        other.add(section);
      }
    }
    return <YtSection>[...playable, ...other];
  }

  List<YtSection> _dedupeSections(List<YtSection> sections) {
    final seenTitles = <String>{};
    final seenItems = <String>{};
    final result = <YtSection>[];
    for (final section in sections) {
      final titleKey = section.title.trim().toLowerCase();
      if (titleKey.isEmpty || seenTitles.contains(titleKey)) continue;
      final items = <YtTrack>[];
      for (final item in section.items) {
        final key = _itemKey(item);
        if (key == null || !seenItems.add(key)) continue;
        items.add(item);
      }
      if (items.isEmpty) continue;
      seenTitles.add(titleKey);
      result.add(YtSection(title: section.title, items: items));
    }
    return result;
  }

  String? _itemKey(YtTrack item) {
    if (item.videoId != null && item.videoId!.isNotEmpty) return item.videoId;
    if (item.playlistId != null && item.playlistId!.isNotEmpty) {
      return item.playlistId;
    }
    if (item.browseId != null && item.browseId!.isNotEmpty) {
      return item.browseId;
    }
    final key = '${item.title}|${item.subtitle}';
    return key.trim().isEmpty ? null : key;
  }

  List<YtTrack> _dedupTracks(List<YtTrack> tracks) {
    final seen = <String>{};
    final result = <YtTrack>[];
    for (final track in tracks) {
      final key = _itemKey(track);
      if (key == null || !seen.add(key)) continue;
      result.add(track);
    }
    return result;
  }
}

final homeProvider = AsyncNotifierProvider<HomeNotifier, List<YtSection>>(
  HomeNotifier.new,
);

/// Layar Home premium: feed kaya (5–8 shelf playable-first), pull-to-refresh,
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
        _showGlassSnack(context, 'Gagal memuat lagu dari mix/playlist ini');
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
            'Jaylircy · Dari YTMusic · Mode $mode',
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
            child: CustomScrollView(
              slivers: <Widget>[
                SliverToBoxAdapter(child: _header(ref)),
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
                  error: (Object error, StackTrace stackTrace) => _error(ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
