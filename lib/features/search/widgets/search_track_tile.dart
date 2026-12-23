import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/unified_track.dart';

/// Kartu item track hasil search (shelf horizontal).
///
/// Memakai cover HD dari Deezer enrichment (`track.thumbnail`) bila ada,
/// fallback thumbnail YTMusic. Item tanpa videoId (album/artist/playlist)
/// tetap ditampilkan dengan label "Detail".
class SearchTrackTile extends StatelessWidget {
  const SearchTrackTile({
    super.key,
    required this.track,
    required this.onTap,
  });

  final UnifiedTrack track;
  final VoidCallback onTap;

  String get _thumbnail {
    final direct = track.thumbnail;
    if (direct != null && direct.isNotEmpty) return direct;
    if (track.ytThumbnails.isNotEmpty) {
      final best = track.ytThumbnails.reduce(
        (a, b) =>
            (a.width ?? 0) * (a.height ?? 0) >= (b.width ?? 0) * (b.height ?? 0)
                ? a
                : b,
      );
      return best.url;
    }
    return '';
  }

  String get _meta {
    final parts = <String>[
      if (track.album != null && track.album!.isNotEmpty) track.album!,
      if (track.duration != null && track.duration!.isNotEmpty) track.duration!,
    ];
    if (parts.isEmpty && track.durationSeconds != null) {
      final total = track.durationSeconds!;
      return '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')}';
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final url = _thumbnail;
    final hasVideo = track.hasVideoId;
    return GestureDetector(
      onTap: onTap,
      child: RepaintBoundary(
        child: Container(
          width: 150,
          margin: const EdgeInsets.only(left: 16, right: 6, bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.albumRadius),
                child: url.isEmpty
                    ? Container(
                        width: 140,
                        height: 140,
                        color: AppTheme.surfaceElevated,
                        alignment: Alignment.center,
                        child: const Icon(
                          CupertinoIcons.music_note,
                          color: AppTheme.textMuted,
                          size: 34,
                        ),
                      )
                    : CachedNetworkImage(
                        imageUrl: url,
                        width: 140,
                        height: 140,
                        fit: BoxFit.cover,
                        memCacheWidth: 320,
                        maxWidthDiskCache: 320,
                        fadeInDuration: const Duration(milliseconds: 120),
                        errorWidget: (_, __, ___) => Container(
                          width: 140,
                          height: 140,
                          color: AppTheme.surfaceElevated,
                          alignment: Alignment.center,
                          child: const Icon(
                            CupertinoIcons.music_note,
                            color: AppTheme.textMuted,
                            size: 34,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 6),
              Text(
                track.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textOnDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                track.artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: <Widget>[
                  if (_meta.isNotEmpty)
                    Expanded(
                      child: Text(
                        _meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  if (!hasVideo)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.glassBorder,
                          width: 1,
                        ),
                      ),
                      child: const Text(
                        'Detail',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 9,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tile hasil search vertikal (cover 64 + judul/artis/meta).
class SearchListTile extends StatelessWidget {
  const SearchListTile({
    super.key,
    required this.track,
    required this.onTap,
  });

  final UnifiedTrack track;
  final VoidCallback onTap;

  String get _thumbnail {
    final direct = track.thumbnail;
    if (direct != null && direct.isNotEmpty) return direct;
    if (track.ytThumbnails.isNotEmpty) {
      final best = track.ytThumbnails.reduce(
        (a, b) =>
            (a.width ?? 0) * (a.height ?? 0) >= (b.width ?? 0) * (b.height ?? 0)
                ? a
                : b,
      );
      return best.url;
    }
    return '';
  }

  String get _meta {
    final parts = <String>[
      if (track.album != null && track.album!.isNotEmpty) track.album!,
      if (track.duration != null && track.duration!.isNotEmpty) track.duration!,
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final url = _thumbnail;
    return GestureDetector(
      onTap: onTap,
      child: RepaintBoundary(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: AppTheme.cardDecoration,
          child: Row(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: url.isEmpty
                      ? Container(
                          width: 64,
                          height: 64,
                          color: AppTheme.surfaceElevated,
                          alignment: Alignment.center,
                          child: const Icon(
                            CupertinoIcons.music_note,
                            color: AppTheme.textMuted,
                            size: 26,
                          ),
                        )
                      : CachedNetworkImage(
                          imageUrl: url,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          memCacheWidth: 160,
                          maxWidthDiskCache: 160,
                          errorWidget: (_, __, ___) => Container(
                            width: 64,
                            height: 64,
                            color: AppTheme.surfaceElevated,
                            alignment: Alignment.center,
                            child: const Icon(
                              CupertinoIcons.music_note,
                              color: AppTheme.textMuted,
                              size: 26,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      track.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textOnDark,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      track.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    if (_meta.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        _meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!track.hasVideoId)
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(
                    CupertinoIcons.info_circle,
                    color: AppTheme.textMuted,
                    size: 18,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Skeleton satu baris hasil search (shimmer halus).
class SearchSkeletonRow extends StatefulWidget {
  const SearchSkeletonRow({super.key});

  @override
  State<SearchSkeletonRow> createState() => _SearchSkeletonRowState();
}

class _SearchSkeletonRowState extends State<SearchSkeletonRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final value = _controller.value;
        return Container(
          height: 72,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: <Color>[
                AppTheme.surfaceElevated,
                AppTheme.surfaceElevated.withAlpha(128),
                AppTheme.surfaceElevated,
              ],
              stops: const <double>[0.0, 0.5, 1.0],
              transform: GradientRotation(value * 3.14159 * 2),
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 60,
                height: 60,
                color: AppTheme.surface,
                margin: const EdgeInsets.all(6),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 160,
                      height: 14,
                      color: AppTheme.surface,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 100,
                      height: 12,
                      color: AppTheme.surface,
                    ),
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
