import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../data/models/yt_track.dart';

/// Kartu artwork Home (148 square + judul 1 baris + subtitle 2 baris).
///
/// Lebar teks dibatasi 148 agar tidak terpotong di tepi kanan (mis.
/// "DI CARI ONTY ONT..."), dengan ellipsis. Tanpa border kotak; shadow
/// halus blur ≤ 12. Press scale 0.96 + haptic via [PressableScale].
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
    // isPlayable = videoId (YTMusic) atau source non-ytmusic + sourceId (ADMUSIFY/SoundCloud).
    final playable = track.isPlayable;
    return PressableScale(
      onTap: onTap,
      child: RepaintBoundary(
        child: Container(
          width: 152,
          margin: const EdgeInsets.only(right: 14, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: 148,
                child: Stack(
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.albumRadius),
                      child: url.isEmpty
                          ? Container(
                              width: 148,
                              height: 148,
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
                              width: 148,
                              height: 148,
                              fit: BoxFit.cover,
                              memCacheWidth: 320,
                              maxWidthDiskCache: 320,
                              fadeInDuration: const Duration(milliseconds: 120),
                              errorWidget: (_, __, ___) => Container(
                                width: 148,
                                height: 148,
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
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: playable
                              ? const Color(0xCC7C3AED)
                              : const Color(0x99000000),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          playable
                              ? CupertinoIcons.play_fill
                              : CupertinoIcons.music_note,
                          color: Colors.white,
                          size: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 148,
                child: Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.cardTitle.copyWith(fontSize: 14),
                ),
              ),
              const SizedBox(height: 2),
              SizedBox(
                width: 148,
                child: Text(
                  track.subtitle.isEmpty ? '-' : track.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.subtitle.copyWith(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
