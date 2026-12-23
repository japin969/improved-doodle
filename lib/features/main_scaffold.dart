import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../services/playback_controller.dart';
import './home/home_screen.dart';
import './library/library_screen.dart';
import './profile/profile_screen.dart';
import './search/search_screen.dart';

/// Scaffold utama: 4 tab (Home/Search/Library/Profile) dengan IndexedStack
/// dan bottom nav glass iOS-style (tanpa blur).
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
    'Home',
    'Search',
    'Library',
    'Profile',
  ];

  static const List<IconData> _icons = <IconData>[
    CupertinoIcons.house_fill,
    CupertinoIcons.search,
    CupertinoIcons.book_fill,
    CupertinoIcons.person_crop_circle_fill,
  ];

  @override
  Widget build(BuildContext context) {
    final playback = ref.watch(playbackStateProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (playback.currentTitle != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _PlaybackBar(playback: playback),
                ),
              _GlassNavBar(
                index: _index,
                labels: _labels,
                icons: _icons,
                onTap: (int index) {
                  HapticFeedback.lightImpact();
                  setState(() => _index = index);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom nav glass: solid hex alpha + border tipis + gradient highlight atas.
class _GlassNavBar extends StatelessWidget {
  const _GlassNavBar({
    required this.index,
    required this.labels,
    required this.icons,
    required this.onTap,
  });

  final int index;
  final List<String> labels;
  final List<IconData> icons;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xCC0D0D12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x1AFFFFFF), width: 1),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0x14FFFFFF), Color(0x00000000)],
          stops: <double>[0.0, 0.3],
        ),
      ),
      child: Row(
        children: List<Widget>.generate(labels.length, (int i) {
          final active = i == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(i),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      icons[i],
                      size: 22,
                      color: active ? AppTheme.seed : const Color(0xFF8A8A99),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: active ? AppTheme.seed : const Color(0xFF8A8A99),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Bar tipis glass di atas bottom nav saat ada lagu yang diputar.
class _PlaybackBar extends StatelessWidget {
  const _PlaybackBar({required this.playback});

  final PlaybackStateUI playback;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xCC0D0D12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x1AFFFFFF), width: 1),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0x14FFFFFF), Color(0x00000000)],
          stops: <double>[0.0, 0.3],
        ),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            CupertinoIcons.music_note,
            color: AppTheme.seed,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              playback.currentTitle ?? 'Memutar',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.textOnDark,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Icon(
            playback.isPlaying
                ? CupertinoIcons.pause
                : CupertinoIcons.play_fill,
            color: AppTheme.textSecondary,
            size: 16,
          ),
        ],
      ),
    );
  }
}
