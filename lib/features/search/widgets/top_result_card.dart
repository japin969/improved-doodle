import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../data/models/yt_top_result.dart';

/// Kartu hasil utama search (premium). Tap memakai resolver playability
/// (videoId/browseId) — tidak ada "coming soon" untuk mix/playlist/album.
class TopResultCard extends StatelessWidget {
  const TopResultCard({
    super.key,
    required this.result,
    required this.onTap,
  });

  final YtTopResult result;
  final VoidCallback onTap;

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

  @override
  Widget build(BuildContext context) {
    final url = _banner;
    return PressableScale(
      onTap: onTap,
      child: RepaintBoundary(
        child: Container(
          height: 150,
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          padding: const EdgeInsets.all(12),
          decoration: AppTheme.cardDecoration,
          child: Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.smallRadius),
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: url.isEmpty
                      ? Container(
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
                  padding: const EdgeInsets.only(right: 8),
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
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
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
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Icon(
                CupertinoIcons.play_fill,
                color: AppTheme.accentPurple,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
