import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/yt_track.dart';

/// Kartu item track untuk shelf horizontal Home.
///
/// Ukuran cover 140 (lebar kartu 150) + judul 1 baris + subtitle 2 baris,
/// supaya shelf tetap nyaman dibaca di layar 3 GB RAM.
class TrackCardHorizontal extends StatelessWidget {
  const TrackCardHorizontal({
    super.key,
    required this.track,
    required this.onTap,
  });

  final YtTrack track;
  final VoidCallback onTap;

  String get _thumbnail {
    if (track.thumbnails.isNotEmpty) {
      final best = track.thumbnails.reduce(
        (a, b) =>
            (a.width ?? 0) * (a.height ?? 0) >= (b.width ?? 0) * (b.height ?? 0)
                ? a
                : b,
      );
      return best.url;
    }
    return track.banner ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final url = _thumbnail;
    return GestureDetector(
      onTap: onTap,
      child: RepaintBoundary(
        child: Container(
          width: 150,
          margin: const EdgeInsets.only(left: 16, right: 6, bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textOnDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                track.subtitle.isEmpty ? '-' : track.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
