import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Placeholder Library (Fase 11/12 akan mengganti dengan library yang live).
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Library',
                      style: TextStyle(
                          color: AppTheme.textOnDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 24)),
                  const SizedBox(height: 2),
                  Text('Koleksi pribadi Anda',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13)),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = _items[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: AppTheme.cardDecoration,
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Icon(item.icon, color: AppTheme.textMuted),
                      ),
                      title: Text(item.title,
                          style: const TextStyle(
                              color: AppTheme.textOnDark,
                              fontWeight: FontWeight.w600)),
                      subtitle: Text(item.subtitle,
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 12)),
                      trailing: const Icon(CupertinoIcons.chevron_right,
                          color: AppTheme.textMuted),
                    ),
                  );
                },
                childCount: _items.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LibItem {
  final IconData icon;
  final String title;
  final String subtitle;
  _LibItem(this.icon, this.title, this.subtitle);
}

final List<_LibItem> _items = <_LibItem>[
  _LibItem(CupertinoIcons.download_circle, 'Downloads', 'Tersedia di update berikutnya'),
  _LibItem(CupertinoIcons.book_solid, 'Playlists', 'Tersedia di update berikutnya'),
  _LibItem(CupertinoIcons.clock, 'Recently Played', 'Tersedia di update berikutnya'),
];
