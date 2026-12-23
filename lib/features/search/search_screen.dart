import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/ambient_background.dart';
import '../../data/models/unified_search_page.dart';
import '../../data/models/unified_search_shelf.dart';
import '../../data/models/unified_track.dart';
import '../../data/models/yt_top_result.dart';
import '../../data/repositories/search_repository.dart';
import '../../services/playback_controller.dart';
import '../../services/scroll_provider.dart';
import 'widgets/filter_chips.dart';
import 'widgets/search_track_tile.dart';
import 'widgets/top_result_card.dart';

const List<String> kSearchFilterLabels = <String>[
  'All',
  'Songs',
  'Albums',
  'Artists',
  'Playlists',
];

const List<String> kSearchFilterValues = <String>[
  'all',
  'songs',
  'albums',
  'artists',
  'playlists',
];

/// State UI search (page + loading flags + error).
class SearchState {
  const SearchState({
    this.query = '',
    this.filter = 'all',
    this.page,
    this.isInitialLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.stackTrace,
  });

  final String query;
  final String filter;
  final UnifiedSearchPage? page;
  final bool isInitialLoading;
  final bool isLoadingMore;
  final Object? error;
  final StackTrace? stackTrace;
}

/// Notifier search: debounce 400ms, filter chips, infinite scroll continuation.
class SearchNotifier extends StateNotifier<SearchState> {
  SearchNotifier(this._repo) : super(const SearchState());

  final SearchRepository _repo;
  Timer? _debounce;
  int _requestId = 0;
  bool _alive = true;

  void setQuery(String value) {
    final query = value.trim();
    _debounce?.cancel();
    if (query.isEmpty) {
      state = SearchState(query: '', filter: state.filter);
      return;
    }
    state = SearchState(query: query, filter: state.filter);
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (_alive) _search(query, state.filter, false);
    });
  }

  void setFilter(String value) {
    final index = kSearchFilterValues.indexOf(value);
    if (index == -1) return;
    final filter = kSearchFilterValues[index];
    if (filter == state.filter) return;
    if (state.query.isEmpty) {
      state = SearchState(query: '', filter: filter);
      return;
    }
    _debounce?.cancel();
    state = SearchState(query: state.query, filter: filter);
    _search(state.query, filter, false);
  }

  Future<void> _search(String query, String filter, bool loadMore) async {
    if (!_alive) return;
    final currentPage = state.page;
    if (loadMore) {
      if (currentPage == null ||
          !currentPage.hasMore ||
          state.isLoadingMore ||
          state.isInitialLoading ||
          state.error != null) {
        return;
      }
    }
    final request = ++_requestId;
    if (loadMore) {
      state = SearchState(
        query: query,
        filter: filter,
        page: currentPage,
        isLoadingMore: true,
      );
    } else {
      state = SearchState(
        query: query,
        filter: filter,
        page: null,
        isInitialLoading: true,
      );
    }
    try {
      final next = await _repo.search(
        query,
        filter: filter,
        continuation: loadMore ? currentPage!.nextContinuation : null,
      );
      if (!_alive || request != _requestId) return;
      if (loadMore) {
        state = SearchState(
          query: query,
          filter: filter,
          page: _mergePages(currentPage!, next),
        );
      } else {
        state = SearchState(query: query, filter: filter, page: next);
      }
    } catch (error, stackTrace) {
      if (!_alive || request != _requestId) return;
      if (loadMore) {
        state = SearchState(
          query: query,
          filter: filter,
          page: currentPage,
          error: error,
          stackTrace: stackTrace,
        );
      } else {
        state = SearchState(
          query: query,
          filter: filter,
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  Future<void> loadMore() {
    final page = state.page;
    if (page == null ||
        !page.hasMore ||
        state.isLoadingMore ||
        state.isInitialLoading ||
        state.error != null) {
      return Future<void>.value();
    }
    return _search(state.query, state.filter, true);
  }

  Future<void> retry() {
    _debounce?.cancel();
    final query = state.query;
    if (query.isEmpty) return Future<void>.value();
    return _search(query, state.filter, false);
  }

  UnifiedSearchPage _mergePages(
    UnifiedSearchPage current,
    UnifiedSearchPage next,
  ) {
    return UnifiedSearchPage(
      query: next.query,
      filter: next.filter,
      topResult: current.topResult,
      shelves: <UnifiedSearchShelf>[...current.shelves, ...next.shelves],
      items: <UnifiedTrack>[...current.items, ...next.items],
      nextContinuation: next.nextContinuation,
      totalResults: next.totalResults,
      enrichedCount: current.enrichedCount + next.enrichedCount,
      deezerCandidateCount: next.deezerCandidateCount,
    );
  }

  @override
  void dispose() {
    _alive = false;
    _debounce?.cancel();
    super.dispose();
  }
}

final searchRepositoryProvider =
    Provider<SearchRepository>((ref) => SearchRepository());

final searchProvider =
    StateNotifierProvider.autoDispose<SearchNotifier, SearchState>(
  (ref) => SearchNotifier(ref.read(searchRepositoryProvider)),
);

/// Layar Search premium: CupertinoSearchTextField, filter chips, hasil
/// vertical (tile 52), infinite scroll, resolver playability untuk semua
/// item (termasuk album/artist/playlist tanpa videoId), skeleton/empty/error.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final metrics = _scrollController.position;
    if (metrics.maxScrollExtent <= 0) return;
    if (metrics.pixels >= metrics.maxScrollExtent - 300) {
      ref.read(searchProvider.notifier).loadMore();
    }
  }

  String _labelForFilter(String value) {
    final index = kSearchFilterValues.indexOf(value);
    if (index == -1) return kSearchFilterLabels.first;
    return kSearchFilterLabels[index];
  }

  void _onFilterLabel(String label) {
    final index = kSearchFilterLabels.indexOf(label);
    if (index == -1) return;
    ref.read(searchProvider.notifier).setFilter(kSearchFilterValues[index]);
  }

  void _play(UnifiedTrack track) {
    _showGlassSnack('Memuat lagu...');
    ref
        .read(playbackControllerProvider.notifier)
        .playUnifiedTrack(track)
        .then((bool ok) {
      if (!ok && mounted) {
        _showGlassSnack('Gagal memuat lagu');
      }
    });
  }

  void _playTopResult(YtTopResult result) {
    _showGlassSnack('Memuat lagu...');
    ref
        .read(playbackControllerProvider.notifier)
        .playTopResult(result)
        .then((bool ok) {
      if (!ok && mounted) {
        _showGlassSnack('Gagal memuat lagu');
      }
    });
  }

  List<UnifiedTrack> _flattenTracks(UnifiedSearchPage page) {
    final seen = <String>{};
    final result = <UnifiedTrack>[];
    final tracks = <UnifiedTrack>[
      ...page.items,
      ...page.shelves.expand((shelf) => shelf.items),
    ];
    for (final track in tracks) {
      final key = track.videoId ??
          track.playlistId ??
          track.browseId ??
          '${track.title}|${track.artist}';
      if (key.isEmpty || !seen.add(key)) continue;
      result.add(track);
    }
    return result;
  }

  void _showGlassSnack(String message) {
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
      padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Search', style: AppTheme.largeTitle),
          SizedBox(height: 6),
          Text(
            'Cari lagu, artis, album, dan playlist',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A22),
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        child: CupertinoSearchTextField(
          controller: _controller,
          placeholder: 'Cari lagu, artis, album...',
          style: const TextStyle(color: AppTheme.textOnDark),
          placeholderStyle: const TextStyle(color: AppTheme.textMuted),
          prefixIcon: const Icon(
            CupertinoIcons.search,
            color: AppTheme.textSecondary,
            size: 20,
          ),
          onChanged: (String value) {
            ref.read(searchProvider.notifier).setQuery(value);
          },
          backgroundColor: Colors.transparent,
        ),
      ),
    );
  }

  Widget _errorSliver(Object error) {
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
                  'Gagal mencari',
                  style: TextStyle(
                    color: AppTheme.textOnDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Coba lagi atau periksa koneksi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 12),
                CupertinoButton(
                  onPressed: () => ref.read(searchProvider.notifier).retry(),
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

  Widget _emptySliver(String query) {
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
                  CupertinoIcons.search,
                  color: AppTheme.textMuted,
                  size: 40,
                ),
                const SizedBox(height: 10),
                Text(
                  'Tidak ada hasil untuk "$query"',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.textOnDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _suggestionsSlivers() {
    const suggestions = <String>[
      'Tulus',
      'Nadia Mukaman',
      'LANY',
      'Arthur',
      'Rosa Putri',
    ];
    return <Widget>[
      SliverFillRemaining(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Suggestions', style: AppTheme.sectionTitle),
              const SizedBox(height: 8),
              const Text(
                'Cari lagu atau tempel link Spotify',
                style: AppTheme.subtitle,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List<Widget>.generate(suggestions.length, (index) {
                  final suggestion = suggestions[index];
                  return GestureDetector(
                    onTap: () {
                      _controller.text = suggestion;
                      ref.read(searchProvider.notifier).setQuery(suggestion);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: const BoxDecoration(
                        color: AppTheme.chipSurface,
                        borderRadius: BorderRadius.all(Radius.circular(999)),
                      ),
                      child: Text(
                        suggestion,
                        style: const TextStyle(
                          color: AppTheme.textOnDark,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildSlivers(SearchState state) {
    if (state.isInitialLoading) {
      return <Widget>[
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => const SearchSkeletonRow(),
            childCount: 5,
          ),
        ),
      ];
    }

    if (state.error != null && state.page == null) {
      return <Widget>[_errorSliver(state.error!)];
    }

    if (state.query.isEmpty) {
      return _suggestionsSlivers();
    }

    final page = state.page;
    if (page == null) {
      return <Widget>[_emptySliver(state.query)];
    }

    final tracks = _flattenTracks(page);
    if (tracks.isEmpty && page.topResult == null) {
      return <Widget>[_emptySliver(state.query)];
    }

    final widgets = <Widget>[];
    final topResult = page.topResult;
    if (topResult != null) {
      widgets.add(
        SliverToBoxAdapter(
          child: TopResultCard(
            result: topResult,
            onTap: () => _playTopResult(topResult),
          ),
        ),
      );
    }

    if (tracks.isNotEmpty) {
      widgets.add(
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final track = tracks[index];
              return SearchListTile(
                track: track,
                onTap: () => _play(track),
              );
            },
            childCount: tracks.length,
          ),
        ),
      );
    }

    if (state.isLoadingMore) {
      widgets.add(
        const SliverToBoxAdapter(child: SearchSkeletonRow()),
      );
    }

    if (state.error != null) {
      widgets.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: CupertinoButton(
                onPressed: () => ref.read(searchProvider.notifier).retry(),
                color: AppTheme.accentPurple,
                child: const Text('Coba lagi'),
              ),
            ),
          ),
        ),
      );
    }

    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const AmbientBackground(),
          NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              ref.read(scrollPixelsProvider.notifier).setPixels(
                    notification.metrics.pixels,
                  );
              return false;
            },
            child: CustomScrollView(
              controller: _scrollController,
              slivers: <Widget>[
                SliverToBoxAdapter(child: _header()),
                SliverToBoxAdapter(child: _searchField()),
                SliverToBoxAdapter(
                  child: FilterChipsRow(
                    filters: kSearchFilterLabels,
                    selected: _labelForFilter(state.filter),
                    onSelected: _onFilterLabel,
                  ),
                ),
                ..._buildSlivers(state),
              ],
            ),
          ),
        ],
      ),
    );
  }
}