import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../data/models/unified_track.dart';

/// Kartu horizontal hasil search (premium, tanpa border kotak).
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
    return PressableScale(
      onTap: onTap,
      child: RepaintBoundary(
        child: Container(
          width: 152,
          margin: const EdgeInsets.only(right: 14, bottom: 8),
          padding: const EdgeInsets.all(8),
          decoration: AppTheme.cardDecoration,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.smallRadius),
                child: url.isEmpty
                    ? Container(
                        width: 112,
                        height: 112,
                        color: AppTheme.surfaceElevated,
                        alignment: Alignment.center,
                        child: const Icon(
                          CupertinoIcons.music_note,
                          color: AppTheme.textMuted,
                          size: 30,
                        ),
                      )
                    : CachedNetworkImage(
                        imageUrl: url,
                        width: 112,
                        height: 112,
                        fit: BoxFit.cover,
                        memCacheWidth: 240,
                        maxWidthDiskCache: 240,
                        errorWidget: (_, __, ___) => Container(
                          width: 112,
                          height: 112,
                          color: AppTheme.surfaceElevated,
                          alignment: Alignment.center,
                          child: const Icon(
                            CupertinoIcons.music_note,
                            color: AppTheme.textMuted,
                            size: 30,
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
                      style: AppTheme.cardTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      track.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.subtitle.copyWith(fontSize: 12),
                    ),
                    if (_meta.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        _meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.small,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tile hasil search vertikal: artwork 52, judul 15 w600, subtitle 13,
/// trailing play/more, padding 10–12, divider tipis (tanpa border kotak).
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

  String get _subtitle {
    final parts = <String>[track.artist];
    if (track.album != null && track.album!.isNotEmpty) parts.add(track.album!);
    if (track.duration != null && track.duration!.isNotEmpty) {
      parts.add(track.duration!);
    } else if (track.durationSeconds != null) {
      final total = track.durationSeconds!;
      parts.add('${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')}');
    }
    return parts.where((p) => p.isNotEmpty).join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final url = _thumbnail;
    final playable = track.isPlayable;
    return PressableScale(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.smallRadius),
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: url.isEmpty
                        ? Container(
                            color: AppTheme.surfaceElevated,
                            alignment: Alignment.center,
                            child: const Icon(
                              CupertinoIcons.music_note,
                              color: AppTheme.textMuted,
                              size: 24,
                            ),
                          )
                        : CachedNetworkImage(
                            imageUrl: url,
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                            memCacheWidth: 120,
                            maxWidthDiskCache: 120,
                            errorWidget: (_, __, ___) => Container(
                              color: AppTheme.surfaceElevated,
                              alignment: Alignment.center,
                              child: const Icon(
                                CupertinoIcons.music_note,
                                color: AppTheme.textMuted,
                                size: 24,
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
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
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  playable
                      ? CupertinoIcons.play_fill
                      : CupertinoIcons.music_note,
                  color: AppTheme.textMuted,
                  size: 20,
                ),
              ],
            ),
            const Divider(height: 1, color: AppTheme.divider),
          ],
        ),
      ),
    );
  }
}

/// Skeleton satu baris hasil search (gelap #16161E).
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
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.skeleton,
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: const <Color>[
                  AppTheme.skeleton,
                  AppTheme.surfaceElevated,
                  AppTheme.skeleton,
                ],
                stops: const <double>[0.0, 0.5, 1.0],
                transform: GradientRotation(value * 3.14159 * 2),
              ),
            ),
            child: Row(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Container(
                    width: 52,
                    height: 52,
                    color: AppTheme.surfaceElevated,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 180,
                        height: 16,
                        color: AppTheme.surfaceElevated,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 120,
                        height: 14,
                        color: AppTheme.surfaceElevated,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
