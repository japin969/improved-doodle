import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/yt_top_result.dart';

/// Kartu hasil utama (top result) search.
///
/// Tap memutar bila [YtTopResult.videoId] ada, otherwise memanggil [onInfo]
/// untuk item non-track (album/artist/playlist).
class TopResultCard extends StatelessWidget {
  const TopResultCard({
    super.key,
    required this.result,
    required this.onPlay,
    required this.onInfo,
  });

  final YtTopResult result;
  final VoidCallback onPlay;
  final VoidCallback onInfo;

  String get _banner {
    final direct = result.banner;
    if (direct != null && direct.isNotEmpty) return direct;
    if (result.thumbnails.isNotEmpty) {
      final best = result.thumbnails.reduce(
        (a, b) =>
            (a.width ?? 0) * (a.height ?? 0) >= (b.width ?? 0) * (b.height ?? 0)
                ? a
                : b,
      );
      return best.url;
    }
    return '';
  }

  bool get _hasVideo => result.videoId != null && result.videoId!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final url = _banner;
    return GestureDetector(
      onTap: _hasVideo ? onPlay : onInfo,
      child: RepaintBoundary(
        child: Container(
          height: 150,
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          decoration: AppTheme.cardDecoration,
          child: Row(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: url.isEmpty
                      ? Container(
                          width: 120,
                          height: 120,
                          color: AppTheme.surfaceElevated,
                          alignment: Alignment.center,
                          child: const Icon(
                            CupertinoIcons.music_note,
                            color: AppTheme.textMuted,
                            size: 36,
                          ),
                        )
                      : CachedNetworkImage(
                          imageUrl: url,
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                          memCacheWidth: 280,
                          maxWidthDiskCache: 280,
                          errorWidget: (_, __, ___) => Container(
                            width: 120,
                            height: 120,
                            color: AppTheme.surfaceElevated,
                            alignment: Alignment.center,
                            child: const Icon(
                              CupertinoIcons.music_note,
                              color: AppTheme.textMuted,
                              size: 36,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        result.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textOnDark,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        result.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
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
