import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/ambient_background.dart';

/// Library placeholder gaya iOS inset (Downloads/Playlists/Recently Played).
/// Logika fungsional tetap Fase 11–12; tampilan premium jadi.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  static const List<_LibItem> _items = <_LibItem>[
    _LibItem(CupertinoIcons.download_circle, 'Downloads', Color(0xFF0A84FF)),
    _LibItem(CupertinoIcons.book, 'Playlists', AppTheme.accentPurple),
    _LibItem(CupertinoIcons.clock, 'Recently Played', Color(0xFF34C759)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const AmbientBackground(),
          CustomScrollView(
            slivers: <Widget>[
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Koleksi', style: AppTheme.largeTitle),
                      SizedBox(height: 4),
                      Text(
                        'Downloads, Playlists, dan Recently Played · segera hadir',
                        style: AppTheme.subtitle,
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _InsetCard(item: _items[index]),
                    childCount: _items.length,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LibItem {
  const _LibItem(this.icon, this.title, this.color);

  final IconData icon;
  final String title;
  final Color color;
}

class _InsetCard extends StatelessWidget {
  const _InsetCard({required this.item});

  final _LibItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.insetGroup,
        borderRadius: BorderRadius.circular(AppTheme.groupRadius),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: item.color.withAlpha(0x33),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, color: item.color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  item.title,
                  style: const TextStyle(
                    color: AppTheme.textOnDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Segera hadir',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
