import 'dart:ui' show ImageFilter;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../services/playback_controller.dart';
import '../../services/scroll_provider.dart';
import './home/home_screen.dart';
import './library/library_screen.dart';
import './profile/profile_screen.dart';
import './search/search_screen.dart';

/// Scaffold utama: 4 tab glass iOS floating dock collapsible + mini bar pemutar.
///
/// Dock melipat (compact, hanya ikon tab aktif) saat scroll ke bawah, dan
/// mekar kembali (4 ikon + label) saat scroll ke atas, dengan AnimatedContainer
/// 250ms Curves.easeOutCubic (Lirava-style floating nav).
class MainScaffold extends ConsumerStatefulWidget {
  const MainScaffold({super.key});

  @override
  ConsumerState<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends ConsumerState<MainScaffold> {
  int _index = 0;

  static const List<Widget> _screens = <Widget>[
    HomeScreen(),
    SearchScreen(),
    LibraryScreen(),
    ProfileScreen(),
  ];

  static const List<String> _labels = <String>[
    'Beranda',
    'Cari',
    'Koleksi',
    'Profil',
  ];

  static const List<IconData> _icons = <IconData>[
    CupertinoIcons.house_fill,
    CupertinoIcons.search,
    CupertinoIcons.square_stack_3d_up_fill,
    CupertinoIcons.person_fill,
  ];

  /// Saat scroll turun melewati header (~120px), dock melipat ke pill kompak.
  static const double _collapseThreshold = 120.0;

  @override
  Widget build(BuildContext context) {
    final playback = ref.watch(playbackStateProvider);
    final scroll = ref.watch(scrollPixelsProvider);
    final collapsed = scroll.scrollingDown && scroll.pixels > _collapseThreshold;
    final showMini = playback.currentTitle != null ||
        playback.isBuffering ||
        playback.isResolving;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (showMini)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _MiniPlayerBar(
                    playback: playback,
                    onToggle: () => ref
                        .read(playbackControllerProvider.notifier)
                        .togglePlayback(),
                  ),
                ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                width: collapsed ? 64.0 : double.infinity,
                height: collapsed ? 52.0 : 76.0,
                child: _GlassDock(
                  index: _index,
                  labels: _labels,
                  icons: _icons,
                  collapsed: collapsed,
                  onTap: (int index) {
                    HapticFeedback.lightImpact();
                    setState(() => _index = index);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mini bar pemutar melayang: artwork 36, judul 13, tombol play/pause bulat.
class _MiniPlayerBar extends StatelessWidget {
  const _MiniPlayerBar({required this.playback, required this.onToggle});

  final PlaybackStateUI playback;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final resolving = playback.isResolving || playback.isBuffering;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          decoration: BoxDecoration(
            color: const Color(0xE61A1A22),
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0x14FFFFFF), Color(0x00000000)],
              stops: <double>[0.0, 0.3],
            ),
          ),
          child: Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: (playback.currentThumbnail == null ||
                          playback.currentThumbnail!.isEmpty)
                      ? Container(
                          color: AppTheme.surfaceElevated,
                          alignment: Alignment.center,
                          child: const Icon(
                            CupertinoIcons.music_note,
                            color: AppTheme.textMuted,
                            size: 18,
                          ),
                        )
                      : CachedNetworkImage(
                          imageUrl: playback.currentThumbnail!,
                          width: 36,
                          height: 36,
                          fit: BoxFit.cover,
                          memCacheWidth: 100,
                          maxWidthDiskCache: 100,
                          errorWidget: (_, __, ___) => Container(
                            color: AppTheme.surfaceElevated,
                            alignment: Alignment.center,
                            child: const Icon(
                              CupertinoIcons.music_note,
                              color: AppTheme.textMuted,
                              size: 18,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      playback.currentTitle ?? 'Memuat lagu...',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textOnDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (playback.currentArtist != null &&
                        playback.currentArtist!.isNotEmpty)
                      Text(
                        playback.currentArtist!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    if (playback.currentSource != null &&
                        playback.currentSource!.isNotEmpty)
                      Text(
                        'Sumber: ${playback.currentSource}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 10,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              if (resolving)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CupertinoActivityIndicator(
                    color: AppTheme.textOnDark,
                    radius: 12,
                  ),
                )
              else
                GestureDetector(
                  onTap: onToggle,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0x338B5CF6),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      playback.isPlaying
                          ? CupertinoIcons.pause
                          : CupertinoIcons.play_fill,
                      color: AppTheme.textOnDark,
                      size: 16,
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

/// Dock glass melayang: pill radius 32, fill hex alpha, highlight gradient
/// tipis, tab aktif dengan pill highlight ungu + AnimatedContainer 200ms.
/// Saat [collapsed] hanya menampilkan ikon tab aktif (tanpa label) dalam
/// pill kompak.
class _GlassDock extends StatelessWidget {
  const _GlassDock({
    required this.index,
    required this.labels,
    required this.icons,
    required this.collapsed,
    required this.onTap,
  });

  final int index;
  final List<String> labels;
  final List<IconData> icons;
  final bool collapsed;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(collapsed ? 26.0 : 32.0),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: collapsed
              ? const EdgeInsets.symmetric(vertical: 8)
              : const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xDD15151D),
            borderRadius: BorderRadius.circular(collapsed ? 26.0 : 32.0),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0x1FFFFFFF), Color(0x00000000)],
              stops: <double>[0.0, 0.3],
            ),
          ),
          child: Row(
            mainAxisAlignment:
                collapsed ? MainAxisAlignment.center : MainAxisAlignment.spaceAround,
            children: List<Widget>.generate(labels.length, (int i) {
              final active = i == index;
              if (collapsed && i != index) return const SizedBox.shrink();
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    padding: collapsed
                        ? const EdgeInsets.symmetric(vertical: 6)
                        : const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: active ? const Color(0x1F8B5CF6) : Colors.transparent,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          icons[i],
                          size: collapsed ? 26.0 : 22.0,
                          color: active
                              ? AppTheme.accentPurple
                              : const Color(0xFF7A7A88),
                        ),
                        if (!collapsed) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            labels[i],
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: active
                                  ? AppTheme.accentPurple
                                  : const Color(0xFF7A7A88),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}