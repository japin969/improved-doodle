import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/unified_search_page.dart';
import '../../data/models/unified_track.dart';
import '../../data/repositories/search_repository.dart';
import '../../services/playback_controller.dart';
import '../home/home_screen.dart';

/// State layar Search (query, filter, hasil, debounce).
class SearchNotifier extends StateNotifier<AsyncValue<UnifiedSearchPage?>> {
  SearchNotifier() : super(const AsyncValue.data(null));

  final SearchRepository _repo = SearchRepository();
  Timer? _debounce;

  String query = '';
  String filter = 'all';
  bool _loading = false;
  bool _alive = true;

  void setQuery(String q) {
    query = q;
    _debounce?.cancel();
    if (q.isEmpty) {
      state = const AsyncValue.data(null);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!_alive) return;
      _search(q);
    });
  }

  void setFilter(String f) {
    filter = f;
    if (query.isNotEmpty) {
      _search(query);
    } else {
      state = const AsyncValue.data(null);
    }
  }

  Future<void> _search(String q) async {
    if (_loading || !_alive) return;
    _loading = true;
    try {
      final page = await _repo.search(q, filter: filter);
      if (!_alive || !mounted) return;
      state = AsyncValue.data(page);
    } catch (e, st) {
      if (!_alive || !mounted) return;
      state = AsyncValue.error(e, st);
    } finally {
      _loading = false;
    }
  }

  /// Infinite scroll vertical: panggil search dengan continuation.
  Future<void> loadMore() async {
    final page = state.valueOrNull;
    if (page == null || !page.hasMore || _loading || !_alive) return;
    _loading = true;
    try {
      final next = await _repo.search(query,
          filter: filter, continuation: page.nextContinuation);
      if (!_alive || !mounted) return;
      final merged = UnifiedSearchPage(
        query: next.query,
        filter: next.filter,
        topResult: next.topResult,
        shelves: [...page.shelves, ...next.shelves],
        items: [...page.items, ...next.items],
        nextContinuation: next.nextContinuation,
        totalResults: next.totalResults,
        enrichedCount: next.enrichedCount,
        deezerCandidateCount: next.deezerCandidateCount,
      );
      state = AsyncValue.data(merged);
    } catch (e, st) {
      if (!_alive || !mounted) return;
      state = AsyncValue.error(e, st);
    } finally {
      _loading = false;
    }
  }

  @override
  void dispose() {
    _alive = false;
    _debounce?.cancel();
    super.dispose();
  }
}

final searchProvider =
    StateNotifierProvider.autoDispose<SearchNotifier, AsyncValue<UnifiedSearchPage?>>(
  (ref) => SearchNotifier(),
);

/// Filter chip satu item.
class FilterChip extends StatelessWidget {
  const FilterChip({super.key, required this.label, required this.value, required this.selected, required this.onTap});

  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.seed : AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.pillRadius),
          border: Border.all(
            color: selected ? AppTheme.seed : AppTheme.glassBorder,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppTheme.textOnDark : AppTheme.textSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

/// Kartu item track horizontal di hasil search.
class SearchTrackTile extends StatelessWidget {
  const SearchTrackTile({
    super.key,
    required this.track,
    required this.onTap,
  });

  final UnifiedTrack track;
  final VoidCallback onTap;

  String _thumb() {
    if (track.ytThumbnails.isNotEmpty) {
      final best = track.ytThumbnails.reduce(
        (a, b) => (a.width ?? 0) * (a.height ?? 0) >=
                (b.width ?? 0) * (b.height ?? 0)
            ? a
            : b,
      );
      return best.url;
    }
    return track.thumbnail ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final url = _thumb();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 164,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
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
              Flexible(
                child: Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textOnDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  track.artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu top result hasil search.
class TopResultCard extends StatelessWidget {
  const TopResultCard({super.key, required this.title, required this.subtitle, required this.browseId});

  final String title;
  final String subtitle;
  final String browseId;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.surfaceElevated,
          content: Row(
            children: [
              const Icon(CupertinoIcons.info_circle,
                  color: AppTheme.accent2, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Detail "$title" akan hadir di Fase 10',
                    style: const TextStyle(color: AppTheme.textOnDark)),
              ),
            ],
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      ),
      child: Container(
        height: 150,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: AppTheme.cardDecoration,
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                'https://i.ytimg.com/$browseId.jpg',
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  width: 120,
                  height: 120,
                  color: AppTheme.surfaceElevated,
                  alignment: Alignment.center,
                  child: const Icon(CupertinoIcons.music_note,
                      color: AppTheme.textMuted, size: 32),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textOnDark,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      )),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeletontas satu baris hasil search.
class SearchSkeletonRow extends StatefulWidget {
  const SearchSkeletonRow({super.key});

  @override
  State<SearchSkeletonRow> createState() => _SearchSkeletonRowState();
}

class _SearchSkeletonRowState extends State<SearchSkeletonRow>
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
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final v = _c.value;
        return Container(
          height: 72,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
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
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                color: AppTheme.surface,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 140,
                      height: 14,
                      color: AppTheme.surface,
                    ),
                    const SizedBox(height: 6),
                    Container(width: 90, height: 12, color: AppTheme.surface),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Layar Search: CupertinoSearchTextField + filter chips + hasil SearchRepository,
/// infinite scroll vertikal, suggestions/empty state.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _textCtrl = TextEditingController();
  Timer? _debounce;

  static const List<String> _filters = <String>['All', 'Songs', 'Albums', 'Artists', 'Playlists'];
  static const List<String> _filterValues = <String>['all', 'songs', 'albums', 'artists', 'playlists'];

  @override
  void dispose() {
    _debounce?.cancel();
    _textCtrl.dispose();
    super.dispose();
  }

  void _onQueryChanged(String q) {
    ref.read(searchProvider.notifier).setQuery(q);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(searchProvider);
    final notifier = ref.read(searchProvider.notifier);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: CupertinoSearchTextField(
                  controller: _textCtrl,
                  placeholder: 'Cari lagu, artis, album...',
                  style: const TextStyle(color: AppTheme.textOnDark),
                  placeholderStyle: const TextStyle(color: AppTheme.textMuted),
                  prefixIcon: const Icon(CupertinoIcons.search,
                      color: AppTheme.textSecondary, size: 20),
                  onChanged: _onQueryChanged,
                  backgroundColor: AppTheme.surface,
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text('Filter',
                    style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _filters.length,
                  itemBuilder: (context, i) {
                    final selected =
                        notifier.filter == _filterValues[i];
                    return Padding(
                      padding: const EdgeInsets.only(
                          left: i == 0 ? 16 : 8, right: 8),
                      child: FilterChip(
                        label: _filters[i],
                        value: _filterValues[i],
                        selected: selected,
                        onTap: () {
                          _textCtrl.text = notifier.query;
                          notifier.setFilter(_filterValues[i]);
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text('Hasil',
                    style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
              ),
            ),
            async.when(
              data: (page) {
                if (notifier.query.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(CupertinoIcons.music_note,
                              color: AppTheme.textMuted, size: 48),
                          const SizedBox(height: 12),
                          Text('Cari lagu atau tempel link Spotify',
                              style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 15)),
                        ],
                      ),
                    ),
                  );
                }
                if (page == null || (page.shelves.isEmpty && page.items.isEmpty)) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(CupertinoIcons.search,
                              color: AppTheme.textMuted, size: 48),
                          const SizedBox(height: 12),
                          Text('Tidak ada hasil untuk "${notifier.query}"',
                              style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 15)),
                        ],
                      ),
                    ),
                  );
                }
                final widgets = <Widget>[];
                if (page.topResult != null) {
                  widgets.add(TopResultCard(
                    title: page.topResult!.title,
                    subtitle: page.topResult!.subtitle,
                    browseId: page.topResult!.browseId ?? '',
                  ));
                  widgets.add(const SizedBox(height: 12));
                }
                for (final shelf in page.shelves) {
                  if (shelf.items.isEmpty) continue;
                  widgets.add(HomeShelfTitle(title: shelf.category));
                  widgets.add(const SizedBox(height: 6));
                  widgets.add(SizedBox(
                    height: 190,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: shelf.items.length,
                      itemBuilder: (context, i) =>
                          SearchTrackTile(
                            track: shelf.items[i],
                            onTap: () {
                              final t = shelf.items[i];
                              if (t.hasVideoId) {
                                ref
                                    .read(playbackControllerProvider.notifier)
                                    .playTrack(
                                  videoId: t.videoId!,
                                  title: t.title,
                                  artist: t.artist,
                                  thumbnail: t.thumbnail,
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor:
                                        AppTheme.surfaceElevated,
                                    content: Row(
                                      children: [
                                        const Icon(CupertinoIcons.info_circle,
                                            color: AppTheme.accent2,
                                            size: 20),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                              'Detail "${t.title}" akan hadir di Fase 10',
                                              style: const TextStyle(
                                                  color: AppTheme.textOnDark)),
                                        ),
                                      ],
                                    ),
                                    duration: const Duration(seconds: 2),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                          ),
                    ),
                  ));
                  widgets.add(const SizedBox(height: 14));
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => widgets[index],
                    childCount: widgets.length,
                  ),
                );
              },
              loading: () => SliverFillRemaining(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    5,
                    (_) => const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: SearchSkeletonRow(),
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
                      Text('Gagal mencari',
                          style: const TextStyle(
                              color: AppTheme.textOnDark,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      CupertinoButton(
                        onPressed: () => notifier.setQuery(notifier.query),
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
