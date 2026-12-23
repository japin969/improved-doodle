import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/yt_section.dart';
import '../../../data/models/yt_track.dart';
import 'track_card_horizontal.dart';

/// Judul shelf, rata kiri.
class HomeShelfTitle extends StatelessWidget {
  const HomeShelfTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
      child: Text(
        title,
        style: const TextStyle(
          color: AppTheme.textOnDark,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      ),
    );
  }
}

/// Satu shelf horizontal + infinite scroll per shelf.
///
/// ScrollController milik shelf; saat dekat ujung (maxScroll - 240) memanggil
/// [onLoadMore] satu kali per kunjungan sampai ujung dilalui lagi. Tidak ada
/// tombol "See all"/"Load more".
class HomeShelf extends StatefulWidget {
  const HomeShelf({
    super.key,
    required this.section,
    required this.onLoadMore,
    required this.onItemTap,
  });

  final YtSection section;
  final VoidCallback onLoadMore;
  final ValueChanged<YtTrack> onItemTap;

  @override
  State<HomeShelf> createState() => _HomeShelfState();
}

class _HomeShelfState extends State<HomeShelf> {
  final ScrollController _controller = ScrollController();
  bool _fired = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final metrics = _controller.position;
    final nearEnd = metrics.maxScrollExtent > 0 &&
        metrics.pixels >= metrics.maxScrollExtent - 240;
    if (nearEnd && !_fired) {
      _fired = true;
      widget.onLoadMore();
    } else if (!nearEnd) {
      _fired = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeShelfTitle(title: widget.section.title),
        SizedBox(
          height: 210,
          child: ListView.builder(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(right: 16),
            itemCount: widget.section.items.length,
            itemBuilder: (context, index) {
              final track = widget.section.items[index];
              return TrackCardHorizontal(
                track: track,
                onTap: () => widget.onItemTap(track),
              );
            },
          ),
        ),
      ],
    );
  }
}
